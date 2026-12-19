import 'package:flutter/material.dart';
import 'package:arcora/core/theme/app_colors.dart';
import 'package:arcora/core/utils/formatters.dart';
import 'package:arcora/core/widgets/app_card.dart';
import 'package:arcora/features/transactions/data/cash_transaction.dart';

/// Baris satu transaksi: ikon bulat hijau/merah, judul, tanggal & kategori,
/// serta nominal berwarna (+ hijau untuk pemasukan, - merah untuk pengeluaran).
class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.transaction, required this.onTap});

  final CashTransaction transaction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isIncome = transaction.type.isIncome;
    final color = isIncome ? AppColors.income : AppColors.expense;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: const EdgeInsets.all(12),
      radius: 18,
      onTap: onTap,
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: isIncome ? p.incomeSoft : p.expenseSoft,
            child: Icon(isIncome ? Icons.arrow_downward_rounded : Icons.shopping_cart_outlined, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '${Formatters.date(transaction.date)} • ${transaction.categoryName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(color: p.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${isIncome ? '+' : '-'} ${Formatters.rupiah(transaction.amount)}',
            style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w800, color: color),
          ),
        ],
      ),
    );
  }
}
