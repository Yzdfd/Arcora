import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:arcora/core/constants/app_constants.dart';
import 'package:arcora/core/errors/app_exception.dart';
import 'package:arcora/core/models/enums.dart';
import 'package:arcora/core/utils/formatters.dart';
import 'package:arcora/features/orders/data/payment_sync.dart';
import 'package:arcora/features/transactions/data/cash_transaction.dart';
import 'package:arcora/features/transactions/data/transaction_filter.dart';

/// Akses data tabel `transaksi_kas` (buku kas: pemasukan & pengeluaran).
class TransactionRepository {
  TransactionRepository(this._client, this._sync);

  final SupabaseClient _client;
  final PaymentSync _sync;

  static const String _select =
      '*, kategori_transaksi(nama_kategori), pengguna(nama), '
      'pesanan(nama_pekerjaan, id_pelanggan, pelanggan(nama))';

  /// Mengambil transaksi sesuai [filter]. Periode, jenis, dan kategori disaring
  /// di server; filter pelanggan disaring di sini karena relasinya melalui pesanan.
  Future<List<CashTransaction>> fetch(TransactionFilter filter) async {
    var query = _client
        .from(DbTables.transactions)
        .select(_select)
        .gte('tanggal', Formatters.toDbDate(filter.range.start))
        .lte('tanggal', Formatters.toDbDate(filter.range.end));
    if (filter.type != null) query = query.eq('jenis', filter.type!.dbValue);
    if (filter.categoryId != null) query = query.eq('id_kategori', filter.categoryId!);

    final rows = await query.order('tanggal', ascending: false);
    final list = rows.map(CashTransaction.fromMap).toList();
    if (filter.customerId == null) return list;
    return list.where((t) => t.customerId == filter.customerId).toList();
  }

  /// [limit] transaksi terbaru tanpa batas periode (untuk beranda).
  Future<List<CashTransaction>> fetchRecent(int limit) async {
    final rows = await _client
        .from(DbTables.transactions)
        .select(_select)
        .order('tanggal', ascending: false)
        .limit(limit);
    return rows.map(CashTransaction.fromMap).toList();
  }

  /// Satu transaksi berdasarkan ID.
  Future<CashTransaction> fetchById(String id) async {
    final row = await _client
        .from(DbTables.transactions)
        .select(_select)
        .eq('id_transaksi', id)
        .maybeSingle();
    if (row == null) throw const AppException('Transaksi tidak ditemukan.');
    return CashTransaction.fromMap(row);
  }

  /// Total pemasukan & pengeluaran seluruh waktu (kartu saldo beranda).
  Future<FinanceSummary> fetchSummary() async {
    final rows = await _client.from(DbTables.transactions).select('jenis, nominal');
    double income = 0;
    double expense = 0;
    for (final row in rows) {
      final amount = (row['nominal'] as num).toDouble();
      if (row['jenis'] == TransactionType.pemasukan.dbValue) {
        income += amount;
      } else {
        expense += amount;
      }
    }
    return FinanceSummary(income: income, expense: expense);
  }

  /// Menyimpan transaksi baru, lalu menyinkronkan status pesanan terkait.
  Future<CashTransaction> create(TransactionDraft draft) async {
    await _assertNotOverpaying(draft);
    final row = await _client
        .from(DbTables.transactions)
        .insert({...draft.toMap(), 'id_pengguna': _client.auth.currentUser!.id})
        .select(_select)
        .single();
    final orderId = row['id_pesanan'] as String?;
    if (orderId != null) await _sync.sync(orderId);
    return CashTransaction.fromMap(row);
  }

  /// Mengubah transaksi. Pesanan lama & baru (bila berbeda) disinkronkan ulang
  /// agar sisa tagihan dan analisis tetap konsisten (aturan PRD).
  Future<CashTransaction> update(
    String id,
    TransactionDraft draft, {
    String? previousOrderId,
  }) async {
    await _assertNotOverpaying(draft, excludingTransactionId: id);
    final row = await _client
        .from(DbTables.transactions)
        .update(draft.toMap())
        .eq('id_transaksi', id)
        .select(_select)
        .single();
    final newOrderId = row['id_pesanan'] as String?;
    if (newOrderId != null) await _sync.sync(newOrderId);
    if (previousOrderId != null && previousOrderId != newOrderId) {
      await _sync.sync(previousOrderId);
    }
    return CashTransaction.fromMap(row);
  }

  /// Hard delete transaksi (keputusan PRD Lampiran A), lalu sinkronkan pesanannya.
  Future<void> delete(CashTransaction transaction) async {
    await _client.from(DbTables.transactions).delete().eq('id_transaksi', transaction.id);
    if (transaction.orderId != null) await _sync.sync(transaction.orderId!);
  }

  /// Menolak pembayaran yang melebihi sisa tagihan (asumsi sementara PRD;
  /// atur lewat `AppConstants.allowOverpayment`).
  Future<void> _assertNotOverpaying(
    TransactionDraft draft, {
    String? excludingTransactionId,
  }) async {
    if (AppConstants.allowOverpayment) return;
    if (!draft.type.isIncome || draft.orderId == null) return;

    final remaining = await _sync.remainingFor(
      draft.orderId!,
      excludingTransactionId: excludingTransactionId,
    );
    if (draft.amount > remaining) {
      throw AppException(
        'Nominal melebihi sisa tagihan pesanan (${Formatters.rupiah(remaining)}).',
      );
    }
  }
}
