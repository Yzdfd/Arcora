import 'package:flutter/material.dart';
import 'package:arcora/core/models/enums.dart';

/// Filter transaksi sesuai PRD: periode, jenis, kategori, dan pelanggan.
/// Memiliki `==`/`hashCode` sehingga bisa menjadi kunci provider `family`.
class TransactionFilter {
  const TransactionFilter({
    required this.range,
    this.type,
    this.categoryId,
    this.customerId,
  });

  /// Filter bawaan: dari tanggal 1 sampai akhir bulan berjalan.
  /// (PRD belum menetapkan periode default; ini asumsi sementara.)
  factory TransactionFilter.thisMonth() {
    final now = DateTime.now();
    return TransactionFilter(
      range: DateTimeRange(
        start: DateTime(now.year, now.month, 1),
        end: DateTime(now.year, now.month + 1, 0),
      ),
    );
  }

  final DateTimeRange range;
  final TransactionType? type;
  final String? categoryId;
  final String? customerId;

  /// True bila ada filter selain periode (untuk menandai ikon filter).
  bool get hasExtraFilters => type != null || categoryId != null || customerId != null;

  /// Salinan dengan nilai tertentu diganti. Gunakan `clear*` untuk menghapus filter.
  TransactionFilter copyWith({
    DateTimeRange? range,
    TransactionType? type,
    String? categoryId,
    String? customerId,
    bool clearType = false,
    bool clearCategory = false,
    bool clearCustomer = false,
  }) {
    return TransactionFilter(
      range: range ?? this.range,
      type: clearType ? null : (type ?? this.type),
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      customerId: clearCustomer ? null : (customerId ?? this.customerId),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TransactionFilter &&
      other.range == range &&
      other.type == type &&
      other.categoryId == categoryId &&
      other.customerId == customerId;

  @override
  int get hashCode => Object.hash(range, type, categoryId, customerId);
}

/// Ringkasan angka kas: total pemasukan, pengeluaran, dan selisihnya.
class FinanceSummary {
  const FinanceSummary({this.income = 0, this.expense = 0});

  final double income;
  final double expense;

  /// Selisih kas = pemasukan - pengeluaran (rumus PRD "Selisih kas periode").
  double get balance => income - expense;
}
