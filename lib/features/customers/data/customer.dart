/// Pelanggan bengkel (baris tabel `pelanggan`).
class Customer {
  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    this.address,
  });

  final String id;
  final String name;

  /// Nomor WhatsApp format DB `62xxxxxxxxxx`.
  final String phone;
  final String? address;

  /// Membuat objek dari satu baris hasil query.
  factory Customer.fromMap(Map<String, dynamic> map) => Customer(
        id: map['id_pelanggan'] as String,
        name: (map['nama'] as String?) ?? '-',
        phone: (map['nomor_hp'] as String?) ?? '',
        address: map['alamat'] as String?,
      );

  /// Inisial nama untuk avatar.
  String get initial => name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();
}

/// Data isian form pelanggan.
class CustomerDraft {
  const CustomerDraft({required this.name, required this.phone, this.address});

  final String name;

  /// Sudah dinormalisasi ke format `62...`.
  final String phone;
  final String? address;

  /// Peta kolom untuk insert/update.
  Map<String, dynamic> toMap() => {
        'nama': name.trim(),
        'nomor_hp': phone,
        'alamat': (address == null || address!.trim().isEmpty) ? null : address!.trim(),
      };
}
