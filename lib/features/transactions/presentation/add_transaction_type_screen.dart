import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:arcora/app/router.dart';
import 'package:arcora/core/models/enums.dart';
import 'package:arcora/core/theme/app_colors.dart';
import 'package:arcora/features/transactions/presentation/transaction_form_screen.dart';

/// Langkah 1 tambah transaksi: pilih Pemasukan atau Pengeluaran (sesuai desain
/// "Add Transaction"). Jenis menentukan daftar kategori di langkah berikutnya.
class AddTransactionTypeScreen extends StatelessWidget {
  const AddTransactionTypeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Transaksi')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Text(
              'Jenis transaksi apa yang ingin dicatat?',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 28),
            _TypeCard(
              title: 'Pemasukan',
              subtitle: 'Catat uang masuk\n(mis. pembayaran jasa, DP, pelunasan)',
              icon: Icons.arrow_downward,
              color: AppColors.income,
              softColor: AppColors.income.withValues(alpha: 0.15),
              onTap: () => context.pushReplacement(
                AppRoutes.transactionForm,
                extra: const TransactionFormArgs(type: TransactionType.pemasukan),
              ),
            ),
            const SizedBox(height: 20),
            _TypeCard(
              title: 'Pengeluaran',
              subtitle: 'Catat uang keluar\n(mis. bahan, listrik, peralatan)',
              icon: Icons.arrow_upward,
              color: AppColors.expense,
              softColor: AppColors.expense.withValues(alpha: 0.15),
              onTap: () => context.pushReplacement(
                AppRoutes.transactionForm,
                extra: const TransactionFormArgs(type: TransactionType.pengeluaran),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu besar pilihan jenis transaksi.
class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.softColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color softColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: softColor.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: softColor),
          ),
          child: Row(
            children: [
              CircleAvatar(radius: 30, backgroundColor: softColor, child: Icon(icon, color: color, size: 32)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
