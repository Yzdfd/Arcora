import 'dart:math' as math;

import 'package:arcora/core/models/enums.dart';
import 'package:arcora/core/utils/formatters.dart';

/// Satu pembayaran pesanan (transaksi pemasukan yang terhubung ke pesanan).
class OrderPayment {
  const OrderPayment({
    required this.id,
    required this.date,
    required this.amount,
    this.method,
    this.description,
  });

  final String id;
  final DateTime date;
  final double amount;
  final String? method;
  final String? description;

  /// Membuat objek dari elemen embed `transaksi_kas`.
  factory OrderPayment.fromMap(Map<String, dynamic> map) => OrderPayment(
        id: map['id_transaksi'] as String,
        date: Formatters.fromDbDate(map['tanggal'] as String),
        amount: (map['nominal'] as num).toDouble(),
        method: map['metode_pembayaran'] as String?,
        description: map['keterangan'] as String?,
      );
}

/// Pesanan pelanggan (baris `pesanan`) beserta pelanggan & riwayat pembayarannya.
///
/// Rumus PRD: sisa tagihan = nilai pesanan - total pembayaran valid.
class Order {
  const Order({
    required this.id,
    required this.customerId,
    required this.jobName,
    required this.orderDate,
    required this.value,
    required this.dpAmount,
    required this.dpStatus,
    required this.jobStatus,
    required this.paymentStatus,
    required this.customerName,
    required this.customerPhone,
    this.customerAddress,
    this.payments = const [],
  });

  final String id;
  final String customerId;
  final String jobName;
  final DateTime orderDate;
  final double value;
  final double dpAmount;
  final DpStatus dpStatus;
  final JobStatus jobStatus;
  final PaymentStatus paymentStatus;
  final String customerName;
  final String customerPhone;
  final String? customerAddress;

  /// Pembayaran (pemasukan) yang terhubung ke pesanan ini, terbaru di atas.
  final List<OrderPayment> payments;

  /// Membuat objek dari baris query dengan embed `pelanggan` & `transaksi_kas`.
  factory Order.fromMap(Map<String, dynamic> map) {
    final customer = map['pelanggan'] as Map<String, dynamic>?;
    final rawPayments = (map['transaksi_kas'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>()
        .where((p) => p['jenis'] == 'pemasukan')
        .map(OrderPayment.fromMap)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return Order(
      id: map['id_pesanan'] as String,
      customerId: map['id_pelanggan'] as String,
      jobName: (map['nama_pekerjaan'] as String?) ?? '-',
      orderDate: Formatters.fromDbDate(map['tanggal_pesanan'] as String),
      value: (map['nilai_pesanan'] as num).toDouble(),
      dpAmount: ((map['jumlah_dp'] as num?) ?? 0).toDouble(),
      dpStatus: DpStatus.fromDb(map['status_dp'] as String?),
      jobStatus: JobStatus.fromDb(map['status_pekerjaan'] as String?),
      paymentStatus: PaymentStatus.fromDb(map['status_pembayaran'] as String?),
      customerName: (customer?['nama'] as String?) ?? '-',
      customerPhone: (customer?['nomor_hp'] as String?) ?? '',
      customerAddress: customer?['alamat'] as String?,
      payments: rawPayments,
    );
  }

  /// Total pembayaran yang sudah diterima.
  double get totalPaid => payments.fold(0.0, (sum, p) => sum + p.amount);

  /// Sisa tagihan (tidak pernah negatif).
  double get remaining => math.max(0, value - totalPaid);

  /// True bila tagihan sudah lunas.
  bool get isPaidOff => totalPaid >= value;

  /// Nomor invoice tampilan.
  /// [DITAMBAH] Tabel pesanan tidak punya nomor urut, maka diturunkan dari ID.
  String get invoiceNumber => 'INV-${id.substring(0, 6).toUpperCase()}';
}

/// Data isian form pesanan (belum tersimpan).
class OrderDraft {
  const OrderDraft({
    required this.customerId,
    required this.jobName,
    required this.orderDate,
    required this.value,
    required this.jobStatus,
    this.dpAmount = 0,
    this.dpMethod = 'Tunai',
  });

  final String customerId;
  final String jobName;
  final DateTime orderDate;
  final double value;
  final JobStatus jobStatus;

  /// DP awal - hanya dipakai saat membuat pesanan baru.
  final double dpAmount;
  final String dpMethod;

  /// Kolom yang boleh diubah saat insert maupun update.
  Map<String, dynamic> toMap() => {
        'id_pelanggan': customerId,
        'nama_pekerjaan': jobName.trim(),
        'tanggal_pesanan': Formatters.toDbDate(orderDate),
        'nilai_pesanan': value,
        'status_pekerjaan': jobStatus.dbValue,
      };
}
