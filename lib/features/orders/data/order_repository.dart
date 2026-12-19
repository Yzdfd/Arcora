import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:arcora/core/constants/app_constants.dart';
import 'package:arcora/core/errors/app_exception.dart';
import 'package:arcora/core/models/enums.dart';
import 'package:arcora/core/utils/formatters.dart';
import 'package:arcora/features/categories/data/category_repository.dart';
import 'package:arcora/features/orders/data/order.dart';
import 'package:arcora/features/orders/data/payment_sync.dart';

/// Akses data tabel `pesanan` (disajikan di UI sebagai "Invoice / Pesanan").
class OrderRepository {
  OrderRepository(this._client, this._sync, this._categories);

  final SupabaseClient _client;
  final PaymentSync _sync;
  final CategoryRepository _categories;

  static const String _select =
      '*, pelanggan(nama, nomor_hp, alamat), '
      'transaksi_kas(id_transaksi, tanggal, nominal, jenis, metode_pembayaran, keterangan)';

  /// Semua pesanan, terbaru di atas.
  Future<List<Order>> fetchAll() async {
    final rows = await _client
        .from(DbTables.orders)
        .select(_select)
        .order('tanggal_pesanan', ascending: false);
    return rows.map(Order.fromMap).toList();
  }

  /// Satu pesanan berdasarkan ID.
  Future<Order> fetchById(String id) async {
    final row = await _client
        .from(DbTables.orders)
        .select(_select)
        .eq('id_pesanan', id)
        .maybeSingle();
    if (row == null) throw const AppException('Pesanan tidak ditemukan.');
    return Order.fromMap(row);
  }

  /// Membuat pesanan baru. Bila ada DP, otomatis dicatat sebagai transaksi
  /// pemasukan (kategori "DP Pesanan") agar buku kas & sisa tagihan konsisten.
  ///
  /// [DITAMBAH] Pencatatan DP otomatis; jika gagal, pesanan di-rollback.
  Future<Order> create(OrderDraft draft) async {
    if (draft.dpAmount > draft.value) {
      throw const AppException('Jumlah DP tidak boleh melebihi nilai pesanan!');
    }

    final inserted = await _client
        .from(DbTables.orders)
        .insert({
          ...draft.toMap(),
          'jumlah_dp': draft.dpAmount,
          'status_dp': DpStatus.belumDibayar.dbValue,
          'status_pembayaran': PaymentStatus.belumLunas.dbValue,
        })
        .select('id_pesanan')
        .single();
    final orderId = inserted['id_pesanan'] as String;

    if (draft.dpAmount > 0) {
      try {
        final categoryId = await _categories.findOrCreateId(
          name: AppConstants.dpCategoryName,
          type: TransactionType.pemasukan,
        );
        await _client.from(DbTables.transactions).insert({
          'id_kategori': categoryId,
          'id_pengguna': _client.auth.currentUser!.id,
          'id_pesanan': orderId,
          'jenis': TransactionType.pemasukan.dbValue,
          'nominal': draft.dpAmount,
          'tanggal': Formatters.toDbDate(draft.orderDate),
          'metode_pembayaran': draft.dpMethod,
          'keterangan': 'DP ${draft.jobName.trim()}',
        });
      } catch (_) {
        await _client.from(DbTables.orders).delete().eq('id_pesanan', orderId);
        rethrow;
      }
    }

    await _sync.sync(orderId);
    return fetchById(orderId);
  }

  /// Mengubah data pesanan. DP tidak bisa diubah di sini; tambahan pembayaran
  /// dicatat sebagai transaksi. Nilai pesanan tidak boleh lebih kecil dari
  /// total yang sudah dibayar.
  Future<Order> update(String id, OrderDraft draft) async {
    final current = await fetchById(id);
    if (draft.value < current.totalPaid) {
      throw AppException(
        'Nilai pesanan tidak boleh lebih kecil dari total pembayaran '
        '(${Formatters.rupiah(current.totalPaid)}).',
      );
    }
    await _client.from(DbTables.orders).update(draft.toMap()).eq('id_pesanan', id);
    await _sync.sync(id);
    return fetchById(id);
  }

  /// Mengubah status pengerjaan saja (menunggu -> dikerjakan -> selesai -> diambil).
  /// PRD belum menetapkan aturan transisi, sehingga semua perpindahan diizinkan.
  Future<void> updateJobStatus(String id, JobStatus status) async {
    await _client
        .from(DbTables.orders)
        .update({'status_pekerjaan': status.dbValue})
        .eq('id_pesanan', id);
  }

  /// Hard delete pesanan. Transaksi kas terkait tetap ada (id_pesanan -> NULL).
  Future<void> delete(String id) async {
    await _client.from(DbTables.orders).delete().eq('id_pesanan', id);
  }
}
