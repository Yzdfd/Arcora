/// Jenis transaksi: arah uang (enum DB `enum_jenis_transaksi`).
enum TransactionType {
  pemasukan('pemasukan', 'Pemasukan'),
  pengeluaran('pengeluaran', 'Pengeluaran');

  const TransactionType(this.dbValue, this.label);

  /// Nilai yang disimpan di database.
  final String dbValue;

  /// Teks untuk ditampilkan di UI.
  final String label;

  /// True bila uang masuk.
  bool get isIncome => this == TransactionType.pemasukan;

  /// Mengubah nilai DB menjadi enum (default: pemasukan bila tak dikenal).
  static TransactionType fromDb(String? value) => values.firstWhere(
        (e) => e.dbValue == value,
        orElse: () => TransactionType.pemasukan,
      );
}

/// Status pengerjaan pesanan (enum DB `enum_status_pekerjaan`).
enum JobStatus {
  menunggu('menunggu', 'Menunggu'),
  dikerjakan('dikerjakan', 'Dikerjakan'),
  selesai('selesai', 'Selesai'),
  diambil('diambil', 'Diambil');

  const JobStatus(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static JobStatus fromDb(String? value) => values.firstWhere(
        (e) => e.dbValue == value,
        orElse: () => JobStatus.menunggu,
      );
}

/// Status pembayaran pesanan (enum DB `enum_status_pembayaran`).
enum PaymentStatus {
  belumLunas('belum_lunas', 'Belum Lunas'),
  lunas('lunas', 'Lunas');

  const PaymentStatus(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static PaymentStatus fromDb(String? value) => values.firstWhere(
        (e) => e.dbValue == value,
        orElse: () => PaymentStatus.belumLunas,
      );
}

/// Status DP pesanan (enum DB `enum_status_dp`).
enum DpStatus {
  belumDibayar('belum_dibayar', 'Belum Dibayar'),
  lunas('lunas', 'Lunas');

  const DpStatus(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static DpStatus fromDb(String? value) => values.firstWhere(
        (e) => e.dbValue == value,
        orElse: () => DpStatus.belumDibayar,
      );
}
