import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:arcora/core/models/enums.dart';
import 'package:arcora/core/utils/formatters.dart';
import 'package:arcora/features/reports/domain/report_calculator.dart';
import 'package:arcora/features/transactions/data/cash_transaction.dart';

CashTransaction _tx(TransactionType type, double amount, DateTime date, String category) {
  return CashTransaction(
    id: '${type.name}-$amount',
    categoryId: 'c',
    userId: 'u',
    date: date,
    type: type,
    amount: amount,
    categoryName: category,
  );
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  group('Formatters.normalizePhone', () {
    test('mengubah awalan 0 menjadi 62', () {
      expect(Formatters.normalizePhone('0812-3456-7890'), '6281234567890');
    });
    test('membiarkan format 62 & membuang tanda +', () {
      expect(Formatters.normalizePhone('+62 812 3456 7890'), '6281234567890');
    });
  });

  group('ReportCalculator', () {
    final range = DateTimeRange(start: DateTime(2026, 10, 1), end: DateTime(2026, 10, 31));
    final data = ReportCalculator.build([
      _tx(TransactionType.pemasukan, 1000000, DateTime(2026, 10, 2), 'Jasa Las'),
      _tx(TransactionType.pengeluaran, 300000, DateTime(2026, 10, 9), 'Pembelian Bahan'),
      _tx(TransactionType.pengeluaran, 100000, DateTime(2026, 10, 20), 'Transportasi'),
    ], range);

    test('selisih kas = pemasukan - pengeluaran', () {
      expect(data.summary.income, 1000000);
      expect(data.summary.expense, 400000);
      expect(data.summary.balance, 600000);
    });

    test('persentase kategori pengeluaran berjumlah 100', () {
      final total = data.expenseShares.fold<double>(0, (s, e) => s + e.percent);
      expect(total, closeTo(100, 0.001));
      expect(data.expenseShares.first.name, 'Pembelian Bahan');
    });

    test('periode 31 hari dikelompokkan mingguan', () {
      expect(data.buckets.length, 5);
    });
  });
}
