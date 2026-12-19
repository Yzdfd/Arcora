import 'package:flutter/material.dart';
import 'package:arcora/core/theme/app_colors.dart';
import 'package:arcora/core/utils/formatters.dart';
import 'package:arcora/core/widgets/app_card.dart';
import 'package:arcora/core/widgets/status_chip.dart';
import 'package:arcora/features/orders/data/order.dart';

/// Kartu satu pesanan di daftar invoice: kode INV, pekerjaan, tanggal,
/// pelanggan, nominal, dan status pembayaran (Lunas / Belum Lunas).
class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, required this.onTap});

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.all(12),
      radius: 18,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(color: p.primarySoft, borderRadius: BorderRadius.circular(14)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.description_outlined, size: 26, color: AppColors.primaryDeep),
                const SizedBox(height: 2),
                Text(
                  order.invoiceNumber.replaceFirst('INV-', ''),
                  style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        order.jobName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: 6),
                    order.isPaidOff ? const StatusChip.paid() : const StatusChip.pending(),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${Formatters.date(order.orderDate)} • ${order.jobStatus.label}',
                  style: textTheme.bodySmall?.copyWith(color: p.textSecondary),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(Icons.person, size: 14, color: p.textSecondary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(order.customerName,
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: textTheme.bodySmall),
                    ),
                    Text(Formatters.rupiah(order.value),
                        style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
