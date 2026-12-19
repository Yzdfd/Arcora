/// Konstanta global aplikasi (nama, role, aturan bisnis, dan nama tabel).
abstract final class AppConstants {
  /// Nama produk. [DIUBAH v1] "WeldFinance" -> "Arcora" (sesuai desain UI).
  /// Cukup ubah nilai ini untuk mengganti nama di seluruh layar.
  static const String appName = 'Arcora';

  /// Nama & jenis usaha yang tampil di kartu profil dan invoice.
  /// [DITAMBAH] PRD hanya mendukung satu bengkel, jadi disimpan sebagai
  /// konstanta (belum ada tabel pengaturan bengkel di database).
  static const String workshopName = 'Bengkel Las & Fabrikasi';

  /// Slogan pada halaman welcome.
  static const String tagline =
      'Catat setiap transaksi hari ini, bangun bengkel yang lebih untung esok hari.';

  /// Nilai role di kolom `pengguna.peran`.
  static const String roleOwner = 'owner';
  static const String roleAdmin = 'admin';

  /// Keputusan PRD "Pembayaran berlebih" masih terbuka.
  /// Asumsi sementara: pembayaran yang melebihi sisa tagihan DITOLAK.
  /// Ubah ke `true` bila ingin mengizinkannya.
  static const bool allowOverpayment = false;

  /// Awalan nomor WhatsApp sesuai constraint DB `^62[0-9]{8,13}$`.
  static const String countryCode = '62';

  /// Pilihan metode pembayaran (kolom `transaksi_kas.metode_pembayaran`).
  static const List<String> paymentMethods = [
    'Tunai',
    'Transfer Bank',
    'E-Wallet',
    'Lainnya',
  ];

  /// Nama kategori otomatis untuk DP saat pesanan dibuat.
  static const String dpCategoryName = 'DP Pesanan';

  /// Jumlah transaksi terbaru yang tampil di beranda.
  static const int recentTransactionLimit = 5;

  /// Nama Edge Function Supabase untuk mengelola akun (lihat folder `supabase/`).
  /// [DIUBAH v1] `create-admin` -> `manage-user` (buat, ubah, hapus admin, dan ubah profil sendiri).
  static const String manageUserFunction = 'manage-user';
}

/// Nama tabel database agar tidak ada "magic string" tersebar di kode.
abstract final class DbTables {
  static const String users = 'pengguna';
  static const String customers = 'pelanggan';
  static const String orders = 'pesanan';
  static const String categories = 'kategori_transaksi';
  static const String transactions = 'transaksi_kas';
}
