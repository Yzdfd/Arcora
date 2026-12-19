import 'package:arcora/core/models/enums.dart';
import 'package:arcora/core/utils/formatters.dart';

/// Satu transaksi kas (baris `transaksi_kas`) beserta nama relasinya
/// (kategori, pencatat, pesanan, pelanggan) hasil embed PostgREST.
class CashTransaction {
  const CashTransaction({
    required this.id,
    required this.categoryId,
    required this.userId,
    required this.date,
    required this.type,
    required this.amount,
    required this.categoryName,
    this.paymentMethod,
    this.description,
    this.proof,
    this.orderId,
    this.userName,
    this.orderTitle,
    this.customerId,
    this.customerName,
  });

  final String id;
  final String categoryId;
  final String userId;
  final DateTime date;
  final TransactionType type;
  final double amount;
  final String categoryName;
  final String? paymentMethod;
  final String? description;

  /// Kolom `bukti` (belum dipakai UI; disimpan apa adanya).
  final String? proof;
  final String? orderId;
  final String? userName;
  final String? orderTitle;
  final String? customerId;
  final String? customerName;

  /// Membuat objek dari baris query dengan embed `kategori_transaksi`,
  /// `pengguna`, dan `pesanan(pelanggan)`.
  factory CashTransaction.fromMap(Map<String, dynamic> map) {
    final category = map['kategori_transaksi'] as Map<String, dynamic>?;
    final user = map['pengguna'] as Map<String, dynamic>?;
    final order = map['pesanan'] as Map<String, dynamic>?;
    final customer = order?['pelanggan'] as Map<String, dynamic>?;

    return CashTransaction(
      id: map['id_transaksi'] as String,
      categoryId: map['id_kategori'] as String,
      userId: map['id_pengguna'] as String,
      date: Formatters.fromDbDate(map['tanggal'] as String),
      type: TransactionType.fromDb(map['jenis'] as String?),
      amount: (map['nominal'] as num).toDouble(),
      categoryName: (category?['nama_kategori'] as String?) ?? 'Tanpa kategori',
      paymentMethod: map['metode_pembayaran'] as String?,
      description: map['keterangan'] as String?,
      proof: map['bukti'] as String?,
      orderId: map['id_pesanan'] as String?,
      userName: user?['nama'] as String?,
      orderTitle: order?['nama_pekerjaan'] as String?,
      customerId: order?['id_pelanggan'] as String?,
      customerName: customer?['nama'] as String?,
    );
  }

  /// Judul tampilan: keterangan bila ada, jika tidak nama kategori.
  String get title {
    final text = description?.trim() ?? '';
    return text.isNotEmpty ? text : categoryName;
  }
}

/// Data isian form transaksi (belum tersimpan).
class TransactionDraft {
  const TransactionDraft({
    required this.type,
    required this.categoryId,
    required this.amount,
    required this.date,
    required this.paymentMethod,
    this.description,
    this.orderId,
  });

  final TransactionType type;
  final String categoryId;
  final double amount;
  final DateTime date;
  final String paymentMethod;
  final String? description;

  /// Hanya berlaku untuk pemasukan (pembayaran pesanan). Pengeluaran selalu
  /// dicatat umum tanpa pesanan sesuai keputusan PRD.
  final String? orderId;

  /// Peta kolom untuk insert/update. `id_pesanan` otomatis null untuk pengeluaran.
  Map<String, dynamic> toMap() => {
        'jenis': type.dbValue,
        'id_kategori': categoryId,
        'nominal': amount,
        'tanggal': Formatters.toDbDate(date),
        'metode_pembayaran': paymentMethod,
        'keterangan': (description == null || description!.trim().isEmpty) ? null : description!.trim(),
        'id_pesanan': type.isIncome ? orderId : null,
      };
}
