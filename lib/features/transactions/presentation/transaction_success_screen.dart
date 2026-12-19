import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:arcora/app/router.dart';
import 'package:arcora/core/theme/app_colors.dart';
import 'package:arcora/core/utils/formatters.dart';
import 'package:arcora/core/widgets/app_button.dart';
import 'package:arcora/core/widgets/app_card.dart';
import 'package:arcora/core/widgets/mascot_image.dart';
import 'package:arcora/features/transactions/data/cash_transaction.dart';

/// Layar konfirmasi setelah transaksi berhasil disimpan (centang beranimasi + ringkasan).
class TransactionSuccessScreen extends StatelessWidget {
  const TransactionSuccessScreen({super.key, required this.transaction});

  final CashTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type.isIncome;
    final color = isIncome ? AppColors.income : AppColors.expense;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              // Centang membesar dengan efek memantul.
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.elasticOut,
                builder: (context, value, child) => Transform.scale(scale: value, child: child),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: context.palette.incomeSoft, shape: BoxShape.circle),
                  child: const Icon(Icons.check_rounded, size: 84, color: AppColors.income),
                ),
              ),
              const SizedBox(height: 18),
              Text('Transaksi Tersimpan!',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 24),
              AppCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    _row(context, 'Jenis', transaction.type.label, color),
                    _row(context, 'Keterangan', transaction.title),
                    _row(context, 'Kategori', transaction.categoryName),
                    _row(context, 'Nominal', Formatters.rupiah(transaction.amount), color),
                    _row(context, 'Tanggal', Formatters.date(transaction.date)),
                  ],
                ),
              ),
              const Spacer(),
              const MascotImage(pose: MascotPose.thumbsUp, height: 90),
              const SizedBox(height: 12),
              AppButton(label: 'Kembali ke Beranda', onPressed: () => context.go(AppRoutes.home)),
            ],
          ),
        ),
      ),
    );
  }

  /// Satu baris label-nilai pada kartu ringkasan.
  Widget _row(BuildContext context, String label, String value, [Color? valueColor]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: TextStyle(color: context.palette.textSecondary)),
          ),
          Expanded(child: Text(value, style: TextStyle(fontWeight: FontWeight.w700, color: valueColor))),
        ],
      ),
    );
  }
}
