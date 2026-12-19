import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:arcora/core/models/enums.dart';
import 'package:arcora/core/theme/app_colors.dart';
import 'package:arcora/core/widgets/async_body.dart';
import 'package:arcora/core/widgets/balance_card.dart';
import 'package:arcora/core/widgets/date_range_chip.dart';
import 'package:arcora/core/widgets/fade_slide_in.dart';
import 'package:arcora/core/widgets/skeleton.dart';
import 'package:arcora/features/reports/domain/report_calculator.dart';
import 'package:arcora/features/reports/presentation/widgets/report_charts.dart';
import 'package:arcora/features/transactions/presentation/transaction_filter_sheet.dart';
import 'package:arcora/features/transactions/providers/transaction_providers.dart';

/// Tab "Laporan" / analisis keuangan: ringkasan, grafik batang, dan donut kategori.
///
/// Filter sesuai PRD: periode, jenis, kategori, dan pelanggan.
/// [DIUBAH] Kartu "Total Balance" pada desain menjadi "Estimasi Laba" (selisih kas
/// periode) dengan catatan jelas bahwa rumus laba final belum disepakati.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  /// Jenis yang ditampilkan pada donut rincian kategori.
  TransactionType _breakdownType = TransactionType.pengeluaran;

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(reportFilterProvider);
    final transactions = ref.watch(transactionsByFilterProvider(filter));

    return Scaffold(
      appBar: AppBar(title: const Text('Laporan'), centerTitle: false),
      body: AsyncBody(
        value: transactions,
        loading: const Padding(
          padding: EdgeInsets.all(16),
          child: Shimmer(
            child: Column(
              children: [
                SkeletonBox(height: 46, radius: 16),
                SizedBox(height: 16),
                SkeletonBox(height: 168, radius: 26),
                SizedBox(height: 16),
                SkeletonBox(height: 250, radius: 22),
                SizedBox(height: 16),
                SkeletonBox(height: 170, radius: 22),
              ],
            ),
          ),
        ),
        onRetry: () => ref.invalidate(transactionsByFilterProvider),
        builder: (list) {
          final data = ReportCalculator.build(list, filter.range);
          final shares = _breakdownType.isIncome ? data.incomeShares : data.expenseShares;
          final breakdownTotal = _breakdownType.isIncome ? data.summary.income : data.summary.expense;

          return RefreshIndicator(
            onRefresh: () => ref.refresh(transactionsByFilterProvider(filter).future),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DateRangeChip(
                        range: filter.range,
                        onChanged: (r) => ref.read(reportFilterProvider.notifier).state = filter.copyWith(range: r),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Badge(
                      isLabelVisible: filter.hasExtraFilters,
                      backgroundColor: AppColors.primaryDeep,
                      smallSize: 10,
                      child: IconButton.filledTonal(
                        icon: const Icon(Icons.tune_rounded),
                        onPressed: () async {
                          final result = await showTransactionFilterSheet(context, filter);
                          if (result != null) ref.read(reportFilterProvider.notifier).state = result;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FadeSlideIn(
                  child: BalanceCard(
                  title: 'Estimasi Laba',
                  balance: data.summary.balance,
                  income: data.summary.income,
                  expense: data.summary.expense,
                  footnote: 'Estimasi = pemasukan − pengeluaran pada periode (selisih kas). '
                      'Bukan laba akuntansi; rumus laba final menunggu kesepakatan.',
                  ),
                ),
                const SizedBox(height: 16),
                FadeSlideIn(
                  index: 1,
                  child: ChartCard(
                  title: 'Pemasukan vs Pengeluaran',
                  trailing: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LegendDot(color: AppColors.income, label: 'Pemasukan'),
                      SizedBox(width: 10),
                      LegendDot(color: AppColors.expense, label: 'Pengeluaran'),
                    ],
                  ),
                  child: data.summary.income + data.summary.expense == 0
                      ? const _NoData()
                      : IncomeExpenseBarChart(buckets: data.buckets),
                  ),
                ),
                const SizedBox(height: 16),
                FadeSlideIn(
                  index: 2,
                  child: ChartCard(
                  title: _breakdownType.isIncome ? 'Rincian Pemasukan' : 'Rincian Pengeluaran',
                  trailing: SegmentedButton<TransactionType>(
                    showSelectedIcon: false,
                    style: SegmentedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      selectedBackgroundColor: AppColors.primary,
                      selectedForegroundColor: AppColors.textPrimary,
                    ),
                    segments: const [
                      ButtonSegment(value: TransactionType.pengeluaran, label: Text('Keluar')),
                      ButtonSegment(value: TransactionType.pemasukan, label: Text('Masuk')),
                    ],
                    selected: {_breakdownType},
                    onSelectionChanged: (s) => setState(() => _breakdownType = s.first),
                  ),
                  child: shares.isEmpty
                      ? const _NoData()
                      : CategoryDonut(shares: shares, total: breakdownTotal, centerLabel: 'Total'),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Placeholder bila tidak ada data pada periode terpilih.
class _NoData extends StatelessWidget {
  const _NoData();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 100,
      child: Center(child: Text('Belum ada data pada periode ini.')),
    );
  }
}
