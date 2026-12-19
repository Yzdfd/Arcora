import 'package:url_launcher/url_launcher.dart';
import 'package:arcora/core/constants/app_constants.dart';
import 'package:arcora/core/utils/formatters.dart';
import 'package:arcora/features/orders/data/order.dart';

/// Layanan WhatsApp - PRD "Opsi A": membuka WhatsApp dengan nomor & pesan siap
/// kirim. Pengguna menekan kirim sendiri.
///
/// PENTING (aturan PRD): aplikasi TIDAK boleh mengklaim pesan "terkirim" hanya
/// karena WhatsApp terbuka, sehingga tidak ada status terkirim yang disimpan.
abstract final class WhatsAppService {
  /// Menyusun teks informasi pembayaran dari data pesanan.
  static String buildPaymentMessage(Order order) {
    final buffer = StringBuffer()
      ..writeln('Halo ${order.customerName}, berikut informasi pembayaran dari '
          '${AppConstants.appName} - ${AppConstants.workshopName}:')
      ..writeln()
      ..writeln('No. Pesanan : ${order.invoiceNumber}')
      ..writeln('Pekerjaan   : ${order.jobName}')
      ..writeln('Total       : ${Formatters.rupiah(order.value)}')
      ..writeln('Sudah bayar : ${Formatters.rupiah(order.totalPaid)}')
      ..writeln('Sisa tagihan: ${Formatters.rupiah(order.remaining)}')
      ..writeln()
      ..write(order.isPaidOff
          ? 'Pembayaran sudah LUNAS. Terima kasih!'
          : 'Mohon segera melunasi sisa tagihan. Terima kasih!');
    return buffer.toString();
  }

  /// Membuka chat WhatsApp ke [phone] (format `62xxx`) dengan [message].
  /// Mengembalikan `true` bila aplikasi/halaman WhatsApp berhasil dibuka.
  static Future<bool> openChat({
    required String phone,
    required String message,
  }) {
    final uri = Uri.parse('https://wa.me/$phone?text=${Uri.encodeComponent(message)}');
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
