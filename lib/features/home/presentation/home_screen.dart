import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:arcora/app/router.dart';
import 'package:arcora/core/constants/app_constants.dart';
import 'package:arcora/core/theme/app_colors.dart';
import 'package:arcora/core/widgets/app_card.dart';
import 'package:arcora/core/widgets/async_body.dart';
import 'package:arcora/core/widgets/balance_card.dart';
import 'package:arcora/core/widgets/fade_slide_in.dart';
import 'package:arcora/core/widgets/floating_widget.dart';
import 'package:arcora/core/widgets/mascot_image.dart';
import 'package:arcora/core/widgets/skeleton.dart';
import 'package:arcora/features/auth/providers/auth_providers.dart';
import 'package:arcora/features/transactions/presentation/widgets/transaction_tile.dart';
import 'package:arcora/features/transactions/providers/transaction_providers.dart';

/// Tab "Beranda": header gelap berisi sapaan + maskot + kartu saldo kuning,
/// menu cepat, dan transaksi terbaru.
///
/// [DIUBAH] Menu cepat "Settings" pada desain diganti "Pelanggan" (pengaturan
/// sudah ada di tab Profil, sedangkan pelanggan wajib bisa diakses cepat sesuai PRD).
/// [DIUBAH v1] Tampilan header baru + skeleton loading + animasi muncul.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider).valueOrNull;
    final summary = ref.watch(overallSummaryProvider);
    final recent = ref.watch(recentTransactionsProvider);
    final textTheme = Theme.of(context).textTheme;
    final p = context.palette;

    Future<void> refresh() async {
      ref.invalidate(overallSummaryProvider);
      ref.invalidate(recentTransactionsProvider);
      await ref.read(overallSummaryProvider.future);
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // ===== Header gelap =====
            Container(
              padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 12, 16, 22),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF363B4D), Color(0xFF1B1E29)],
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(34)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                        child: const AppLogo(height: 22),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        AppConstants.appName,
                        style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 126,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          right: 120,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Hai, ${profile?.name.split(' ').first ?? ''}!',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: Colors.white),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Pantau keuangan dan kembangkan bengkelmu dengan mudah.',
                                style: textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.75)),
                              ),
                            ],
                          ),
                        ),
                        const Positioned(
                          right: 0,
                          bottom: 0,
                          child: FloatingWidget(distance: 5, child: MascotImage(pose: MascotPose.thumbsUp, height: 122)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  AsyncBody(
                    value: summary,
                    loading: const SkeletonCard(height: 168),
                    onRetry: () => ref.invalidate(overallSummaryProvider),
                    builder: (s) => BalanceCard(
                      title: 'Total Saldo',
                      balance: s.balance,
                      income: s.income,
                      expense: s.expense,
                      footnote: 'Akumulasi seluruh transaksi (belum memakai saldo awal).',
                    ),
                  ),
                ],
              ),
            ),
            // ===== Menu cepat =====
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 18, 12, 0),
              child: Row(
                children: [
                  _QuickAction(
                    index: 0,
                    icon: Icons.add_card_rounded,
                    label: 'Tambah\nTransaksi',
                    onTap: () => context.push(AppRoutes.transactionNew),
                  ),
                  _QuickAction(
                    index: 1,
                    icon: Icons.bar_chart_rounded,
                    label: 'Lihat\nLaporan',
                    onTap: () => context.go(AppRoutes.reports),
                  ),
                  _QuickAction(
                    index: 2,
                    icon: Icons.receipt_long_rounded,
                    label: 'Pesanan /\nInvoice',
                    onTap: () => context.push(AppRoutes.orders),
                  ),
                  _QuickAction(
                    index: 3,
                    icon: Icons.people_alt_rounded,
                    label: 'Pelanggan',
                    onTap: () => context.push(AppRoutes.customers),
                  ),
                ],
              ),
            ),
            // ===== Transaksi terbaru =====
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
              child: AppCard(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text('Transaksi Terbaru',
                              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                        ),
                        TextButton(
                          onPressed: () => context.go(AppRoutes.transactions),
                          child: const Text('Lihat semua', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                    AsyncBody(
                      value: recent,
                      loading: const SkeletonTiles(),
                      onRetry: () => ref.invalidate(recentTransactionsProvider),
                      builder: (list) {
                        if (list.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                              child: Text('Belum ada transaksi. Mulai catat sekarang!',
                                  style: TextStyle(color: p.textSecondary)),
                            ),
                          );
                        }
                        return Column(
                          children: [
                            for (var i = 0; i < list.length; i++)
                              FadeSlideIn(
                                index: i,
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: TransactionTile(
                                    transaction: list[i],
                                    onTap: () => context.push(AppRoutes.transactionDetail(list[i].id)),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tombol menu cepat: ikon dalam kotak kuning pucat + label di bawahnya.
class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.index, required this.icon, required this.label, required this.onTap});

  final int index;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Expanded(
      child: FadeSlideIn(
        index: index,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Column(
              children: [
                Container(
                  height: 62,
                  width: 62,
                  decoration: BoxDecoration(
                    color: p.primarySoft,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.45)),
                    boxShadow: [BoxShadow(color: p.shadow, blurRadius: 10, offset: const Offset(0, 4))],
                  ),
                  child: Icon(icon, size: 28, color: AppColors.primaryDeep),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, height: 1.2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
