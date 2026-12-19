import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:arcora/core/models/enums.dart';
import 'package:arcora/features/transactions/data/cash_transaction.dart';
import 'package:arcora/features/transactions/data/transaction_filter.dart';

/// Satu kelompok waktu pada grafik batang (hari / minggu / bulan).
class ChartBucket {
  ChartBucket({required this.label});

  final String label;
  double income = 0;
  double expense = 0;
}

/// Porsi satu kategori terhadap total (untuk grafik donut).
class CategoryShare {
  const CategoryShare({required this.name, required this.amount, required this.percent});

  final String name;
  final double amount;

  /// 0-100.
  final double percent;
}

/// Hasil perhitungan lengkap untuk layar Laporan.
class ReportData {
  const ReportData({
    required this.summary,
    required this.buckets,
    required this.expenseShares,
    required this.incomeShares,
  });

  final FinanceSummary summary;
  final List<ChartBucket> buckets;
  final List<CategoryShare> expenseShares;
  final List<CategoryShare> incomeShares;
}

/// Perhitungan analisis keuangan - fungsi murni (tanpa UI/jaringan) sehingga
/// mudah diuji.
///
/// Rumus mengikuti PRD:
/// - total pemasukan  = jumlah transaksi pemasukan dalam filter
/// - total pengeluaran = jumlah transaksi pengeluaran dalam filter
/// - selisih kas      = pemasukan - pengeluaran
///
/// [DITAMBAH] "Estimasi laba" memakai selisih kas. Karena pengeluaran tidak
/// dikaitkan ke pesanan, ini BUKAN laba akuntansi; rumus final menunggu keputusan.
abstract final class ReportCalculator {
  /// Jumlah maksimum irisan donut sebelum sisanya digabung menjadi "Lainnya".
  static const int maxShares = 5;

  /// Menghitung ringkasan, data grafik batang, dan porsi kategori dari [transactions].
  static ReportData build(List<CashTransaction> transactions, DateTimeRange range) {
    double income = 0;
    double expense = 0;
    for (final t in transactions) {
      if (t.type.isIncome) {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }

    return ReportData(
      summary: FinanceSummary(income: income, expense: expense),
      buckets: _buildBuckets(transactions, range),
      expenseShares: _buildShares(transactions, TransactionType.pengeluaran),
      incomeShares: _buildShares(transactions, TransactionType.pemasukan),
    );
  }

  /// Membagi periode menjadi harian (<=14 hari), mingguan (<=92 hari), atau
  /// bulanan, lalu mengisi total tiap kelompok.
  static List<ChartBucket> _buildBuckets(List<CashTransaction> transactions, DateTimeRange range) {
    final days = range.end.difference(range.start).inDays + 1;
    final starts = <DateTime>[];
    var cursor = DateTime(range.start.year, range.start.month, range.start.day);
    while (!cursor.isAfter(range.end)) {
      starts.add(cursor);
      cursor = days <= 14
          ? DateTime(cursor.year, cursor.month, cursor.day + 1)
          : days <= 92
              ? DateTime(cursor.year, cursor.month, cursor.day + 7)
              : DateTime(cursor.year, cursor.month + 1, 1);
    }

    final format = days <= 14
        ? DateFormat('d/M', 'id_ID')
        : days <= 92
            ? DateFormat('d MMM', 'id_ID')
            : DateFormat('MMM yy', 'id_ID');
    final buckets = [for (final s in starts) ChartBucket(label: format.format(s))];

    for (final t in transactions) {
      final date = DateTime(t.date.year, t.date.month, t.date.day);
      var index = starts.lastIndexWhere((s) => !s.isAfter(date));
      index = math.max(0, index);
      if (t.type.isIncome) {
        buckets[index].income += t.amount;
      } else {
        buckets[index].expense += t.amount;
      }
    }
    return buckets;
  }

  /// Mengelompokkan nominal per kategori untuk satu jenis transaksi,
  /// diurutkan dari terbesar; kategori kecil digabung menjadi "Lainnya".
  static List<CategoryShare> _buildShares(List<CashTransaction> transactions, TransactionType type) {
    final totals = <String, double>{};
    for (final t in transactions.where((t) => t.type == type)) {
      totals.update(t.categoryName, (v) => v + t.amount, ifAbsent: () => t.amount);
    }
    final sorted = totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final grand = sorted.fold<double>(0, (sum, e) => sum + e.value);
    if (grand == 0) return const [];

    final top = sorted.take(maxShares).toList();
    final restSum = sorted.skip(maxShares).fold<double>(0, (sum, e) => sum + e.value);
    return [
      for (final e in top) CategoryShare(name: e.key, amount: e.value, percent: e.value / grand * 100),
      if (restSum > 0) CategoryShare(name: 'Lainnya', amount: restSum, percent: restSum / grand * 100),
    ];
  }
}
