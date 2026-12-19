import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:arcora/core/constants/app_constants.dart';
import 'package:arcora/core/models/enums.dart';

/// Menjaga kolom status pesanan tetap konsisten dengan transaksi pembayaran.
///
/// [DITAMBAH] Trigger DB `trigger_validasi_dp` hanya mengubah status saat
/// `jumlah_dp == nilai_pesanan`. Padahal PRD mewajibkan sisa tagihan & status
/// ikut berubah setiap transaksi pembayaran ditambah/diubah/dihapus. Kelas ini
/// menghitung ulang dan memperbarui `status_pembayaran` & `status_dp`.
/// (Alternatif lebih kuat: trigger DB - lihat `supabase/schema_additions.sql`.)
class PaymentSync {
  PaymentSync(this._client);

  final SupabaseClient _client;

  static const String _select =
      'nilai_pesanan, jumlah_dp, status_dp, status_pembayaran, '
      'transaksi_kas(id_transaksi, nominal, jenis)';

  /// Menghitung ulang status pesanan [orderId] dari transaksi pemasukan terkait.
  Future<void> sync(String orderId) async {
    final row = await _client
        .from(DbTables.orders)
        .select(_select)
        .eq('id_pesanan', orderId)
        .maybeSingle();
    if (row == null) return;

    final value = (row['nilai_pesanan'] as num).toDouble();
    final dp = ((row['jumlah_dp'] as num?) ?? 0).toDouble();
    final paid = _sumIncome(row);

    final newPayment = paid >= value ? PaymentStatus.lunas : PaymentStatus.belumLunas;
    final newDp = (dp > 0 && paid >= dp) ? DpStatus.lunas : DpStatus.belumDibayar;

    final changed = newPayment.dbValue != row['status_pembayaran'] ||
        newDp.dbValue != row['status_dp'];
    if (!changed) return;

    await _client.from(DbTables.orders).update({
      'status_pembayaran': newPayment.dbValue,
      'status_dp': newDp.dbValue,
    }).eq('id_pesanan', orderId);
  }

  /// Sisa tagihan pesanan, opsional mengabaikan satu transaksi (saat mengedit
  /// transaksi itu sendiri agar nominal lamanya tidak dihitung dua kali).
  Future<double> remainingFor(String orderId, {String? excludingTransactionId}) async {
    final row = await _client
        .from(DbTables.orders)
        .select(_select)
        .eq('id_pesanan', orderId)
        .maybeSingle();
    if (row == null) return 0;
    final value = (row['nilai_pesanan'] as num).toDouble();
    final paid = _sumIncome(row, excludingTransactionId: excludingTransactionId);
    return (value - paid).clamp(0, double.infinity).toDouble();
  }

  /// Menjumlahkan transaksi pemasukan pada hasil query [row].
  double _sumIncome(Map<String, dynamic> row, {String? excludingTransactionId}) {
    final list = (row['transaksi_kas'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>();
    return list
        .where((t) => t['jenis'] == 'pemasukan' && t['id_transaksi'] != excludingTransactionId)
        .fold<double>(0, (sum, t) => sum + (t['nominal'] as num).toDouble());
  }
}
