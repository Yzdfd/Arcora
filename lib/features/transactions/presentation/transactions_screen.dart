import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:arcora/app/router.dart';
import 'package:arcora/core/theme/app_colors.dart';
import 'package:arcora/core/utils/formatters.dart';
import 'package:arcora/core/widgets/async_body.dart';
import 'package:arcora/core/widgets/date_range_chip.dart';
import 'package:arcora/core/widgets/empty_state.dart';
import 'package:arcora/core/widgets/fade_slide_in.dart';
import 'package:arcora/features/transactions/data/cash_transaction.dart';
import 'package:arcora/features/transactions/presentation/transaction_filter_sheet.dart';
import 'package:arcora/features/transactions/presentation/widgets/transaction_tile.dart';
import 'package:arcora/features/transactions/providers/transaction_providers.dart';

/// Tab "Transaksi": pencarian, filter, pemilih periode, dan daftar transaksi
/// yang dikelompokkan per tanggal.
class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  /// Menyaring daftar menurut kata kunci pada judul, kategori, pelanggan, atau nominal.
  List<CashTransaction> _search(List<CashTransaction> list, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return list;
    return list.where((t) {
      return t.title.toLowerCase().contains(q) ||
          t.categoryName.toLowerCase().contains(q) ||
          (t.customerName ?? '').toLowerCase().contains(q) ||
          t.amount.toStringAsFixed(0).contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final filter = ref.watch(transactionFilterProvider);
    final search = ref.watch(transactionSearchProvider);
    final transactions = ref.watch(transactionsByFilterProvider(filter));

    return Scaffold(
      appBar: AppBar(title: const Text('Transaksi'), centerTitle: false),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.transactionNew),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (v) => ref.read(transactionSearchProvider.notifier).state = v,
                        decoration: const InputDecoration(
                          hintText: 'Cari transaksi...',
                          prefixIcon: Icon(Icons.search),
                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                        ),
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
                          if (result != null) ref.read(transactionFilterProvider.notifier).state = result;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                DateRangeChip(
                  range: filter.range,
                  onChanged: (range) =>
                      ref.read(transactionFilterProvider.notifier).state = filter.copyWith(range: range),
                ),
              ],
            ),
          ),
          Expanded(
            child: AsyncBody(
              value: transactions,
              onRetry: () => ref.invalidate(transactionsByFilterProvider),
              builder: (all) {
                final list = _search(all, search);
                if (list.isEmpty) {
                  return const EmptyState(
                    title: 'Belum ada transaksi',
                    subtitle: 'Tidak ada transaksi pada periode & filter ini.',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () => ref.refresh(transactionsByFilterProvider(filter).future),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      // Judul tanggal muncul bila tanggal berbeda dari item sebelumnya.
                      final showHeader = i == 0 || list[i].date != list[i - 1].date;
                      return FadeSlideIn(
                        index: i,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (showHeader)
                              Padding(
                                padding: EdgeInsets.only(top: i == 0 ? 4 : 14, bottom: 8, left: 4),
                                child: Text(
                                  Formatters.date(list[i].date),
                                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                        color: p.textSecondary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: TransactionTile(
                                transaction: list[i],
                                onTap: () => context.push(AppRoutes.transactionDetail(list[i].id)),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
