import 'package:arcora/core/models/enums.dart';

/// Kategori transaksi (baris tabel `kategori_transaksi`).
/// Jenis (pemasukan/pengeluaran) menentukan arah uang; kategori menjelaskan
/// sumber pemasukan atau tujuan pengeluaran.
class TransactionCategory {
  const TransactionCategory({required this.id, required this.name, required this.type});

  final String id;
  final String name;
  final TransactionType type;

  /// Membuat objek dari satu baris hasil query.
  factory TransactionCategory.fromMap(Map<String, dynamic> map) => TransactionCategory(
        id: map['id_kategori'] as String,
        name: (map['nama_kategori'] as String?) ?? '-',
        type: TransactionType.fromDb(map['jenis'] as String?),
      );
}
