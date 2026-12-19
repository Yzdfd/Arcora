import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:arcora/app/data_refresh.dart';
import 'package:arcora/app/router.dart';
import 'package:arcora/core/theme/app_colors.dart';
import 'package:arcora/core/utils/category_icons.dart';
import 'package:arcora/core/utils/formatters.dart';
import 'package:arcora/core/widgets/app_button.dart';
import 'package:arcora/core/widgets/app_card.dart';
import 'package:arcora/core/widgets/app_dialogs.dart';
import 'package:arcora/core/widgets/async_body.dart';
import 'package:arcora/core/widgets/fade_slide_in.dart';
import 'package:arcora/core/widgets/skeleton.dart';
import 'package:arcora/core/widgets/status_chip.dart';
import 'package:arcora/features/transactions/data/cash_transaction.dart';
import 'package:arcora/features/transactions/presentation/transaction_form_screen.dart';
import 'package:arcora/features/transactions/providers/transaction_providers.dart';

/// Detail satu transaksi dengan aksi Ubah dan Hapus.
class TransactionDetailScreen extends ConsumerWidget {
  const TransactionDetailScreen({super.key, required this.id});

  final String id;

  /// Hapus permanen setelah konfirmasi, lalu kembali ke layar sebelumnya.
  Future<void> _delete(BuildContext context, WidgetRef ref, CashTransaction tx) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus transaksi?',
      message: 'Transaksi akan dihapus permanen dan sisa tagihan/laporan akan dihitung ulang.',
    );
    if (!ok) return;
    try {
      await ref.read(transactionRepositoryProvider).delete(tx);
      if (!context.mounted) return;
      // Urutan penting: `ref` & `context` harus dipakai sebelum layar ditutup.
      invalidateFinanceData(ref);
      showAppSnackBar(context, 'Transaksi dihapus');
      context.pop();
    } catch (error) {
      if (context.mounted) showErrorSnackBar(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transaction = ref.watch(transactionByIdProvider(id));
    final p = context.palette;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Transaksi')),
      body: AsyncBody(
        value: transaction,
        loading: const Padding(padding: EdgeInsets.all(16), child: SkeletonCard(height: 120)),
        onRetry: () => ref.invalidate(transactionByIdProvider(id)),
        builder: (tx) {
          final isIncome = tx.type.isIncome;
          final color = isIncome ? AppColors.income : AppColors.expense;
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  children: [
                    FadeSlideIn(
                      child: AppCard(
                        color: p.primarySoft,
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 34,
                              backgroundColor: isIncome ? p.incomeSoft : p.expenseSoft,
                              child: Icon(isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                                  color: color, size: 34),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(tx.type.label,
                                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                                      const SizedBox(width: 8),
                                      const StatusChip.paid(text: 'Tercatat'),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    Formatters.rupiah(tx.amount),
                                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FadeSlideIn(
                      index: 1,
                      child: AppCard(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            _DetailRow(icon: Icons.description_outlined, label: 'Keterangan', value: tx.title),
                            _DetailRow(icon: CategoryIcons.forName(tx.categoryName), label: 'Kategori', value: tx.categoryName),
                            _DetailRow(icon: Icons.account_balance_wallet_outlined, label: 'Metode Pembayaran', value: tx.paymentMethod ?? '-'),
                            _DetailRow(icon: Icons.calendar_month_outlined, label: 'Tanggal', value: Formatters.date(tx.date)),
                            if (tx.orderId != null)
                              _DetailRow(
                                icon: Icons.receipt_long_outlined,
                                label: 'Pesanan Terkait',
                                value: '${tx.orderTitle ?? '-'}${tx.customerName == null ? '' : ' • ${tx.customerName}'}',
                                onTap: () => context.push(AppRoutes.orderDetail(tx.orderId!)),
                              ),
                            _DetailRow(icon: Icons.person_outline, label: 'Dicatat oleh', value: tx.userName ?? '-', isLast: true),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Ubah',
                          icon: Icons.edit_outlined,
                          style: AppButtonStyle.soft,
                          onPressed: () => context.push(
                            AppRoutes.transactionForm,
                            extra: TransactionFormArgs(type: tx.type, existing: tx),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppButton(
                          label: 'Hapus',
                          icon: Icons.delete_outline,
                          style: AppButtonStyle.danger,
                          onPressed: () => _delete(context, ref, tx),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Satu baris detail: ikon, label kecil, nilai, dan garis pemisah.
class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
    this.isLast = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(border: isLast ? null : Border(bottom: BorderSide(color: p.border))),
        child: Row(
          children: [
            Icon(icon, size: 24, color: AppColors.primaryDeep),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: p.textSecondary)),
                  const SizedBox(height: 2),
                  Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            if (onTap != null) Icon(Icons.chevron_right, color: p.textSecondary),
          ],
        ),
      ),
    );
  }
}
