import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:arcora/app/router.dart';
import 'package:arcora/core/constants/app_constants.dart';
import 'package:arcora/core/providers/theme_provider.dart';
import 'package:arcora/core/theme/app_colors.dart';
import 'package:arcora/core/widgets/app_card.dart';
import 'package:arcora/core/widgets/app_dialogs.dart';
import 'package:arcora/core/widgets/async_body.dart';
import 'package:arcora/core/widgets/fade_slide_in.dart';
import 'package:arcora/core/widgets/mascot_image.dart';
import 'package:arcora/core/widgets/skeleton.dart';
import 'package:arcora/features/auth/data/app_user.dart';
import 'package:arcora/features/auth/providers/auth_providers.dart';

/// Tab "Profil": kartu pengguna, kartu bengkel, menu, dan Keluar.
///
/// [DIUBAH v1] Menu Notifikasi dihapus. "Informasi Akun" + "Keamanan" digabung
/// menjadi "Akun Saya" (bisa mengubah nama, email, password). Menu "Tampilan"
/// kini berfungsi (mode terang / gelap).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  /// Konfirmasi lalu keluar akun. Router otomatis kembali ke halaman login.
  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Keluar dari akun?',
      message: 'Anda perlu login kembali untuk mengakses data bengkel.',
      confirmLabel: 'Keluar',
    );
    if (ok) await ref.read(authRepositoryProvider).signOut();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider);
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil'), centerTitle: false),
      body: AsyncBody(
        value: profile,
        loading: const Padding(padding: EdgeInsets.all(16), child: SkeletonCard(height: 120)),
        onRetry: () => ref.invalidate(currentProfileProvider),
        builder: (user) {
          if (user == null) return const Center(child: Text('Profil tidak ditemukan.'));
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              FadeSlideIn(child: _UserCard(user: user, onTap: () => context.push(AppRoutes.account))),
              const SizedBox(height: 12),
              FadeSlideIn(
                index: 1,
                child: AppCard(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: p.primarySoft, borderRadius: BorderRadius.circular(14)),
                        child: const Icon(Icons.storefront_outlined, size: 26, color: AppColors.primaryDeep),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${AppConstants.appName} Workshop',
                                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                            Text(AppConstants.workshopName,
                                style: textTheme.bodySmall?.copyWith(color: p.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FadeSlideIn(
                index: 2,
                child: AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _MenuItem(
                        icon: Icons.person_outline,
                        title: 'Akun Saya',
                        subtitle: 'Ubah nama, email, dan password',
                        onTap: () => context.push(AppRoutes.account),
                      ),
                      _MenuItem(
                        icon: Icons.people_outline,
                        title: 'Pelanggan',
                        subtitle: 'Kelola data pelanggan',
                        onTap: () => context.push(AppRoutes.customers),
                      ),
                      _MenuItem(
                        icon: Icons.category_outlined,
                        title: 'Kategori Transaksi',
                        subtitle: 'Kelola kategori pemasukan & pengeluaran',
                        onTap: () => context.push(AppRoutes.categories),
                      ),
                      if (user.isOwner)
                        _MenuItem(
                          icon: Icons.admin_panel_settings_outlined,
                          title: 'Kelola Pengguna',
                          subtitle: 'Tambah, ubah, dan hapus akun admin',
                          onTap: () => context.push(AppRoutes.users),
                        ),
                      _MenuItem(
                        icon: isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                        title: 'Tampilan',
                        subtitle: isDark ? 'Mode gelap' : 'Mode terang',
                        onTap: () => _showAppearanceSheet(context),
                      ),
                      _MenuItem(
                        icon: Icons.help_outline,
                        title: 'Bantuan & Dukungan',
                        subtitle: 'Hubungi pengembang aplikasi',
                        onTap: () => showAppSnackBar(context, 'Hubungi owner atau pengembang aplikasi untuk bantuan.'),
                      ),
                      _MenuItem(
                        icon: Icons.info_outline,
                        title: 'Tentang',
                        subtitle: 'Versi aplikasi dan lainnya',
                        isLast: true,
                        onTap: () => showAboutDialog(
                          context: context,
                          applicationName: AppConstants.appName,
                          applicationVersion: '1.1.0',
                          applicationLegalese: 'Aplikasi manajemen keuangan & operasional bengkel las.',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FadeSlideIn(
                index: 3,
                child: AppCard(
                  color: p.primarySoft,
                  bordered: false,
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: ListTile(
                    leading: const Icon(Icons.logout_rounded, color: AppColors.primaryDeep),
                    title: const Text('Keluar', style: TextStyle(fontWeight: FontWeight.w700)),
                    onTap: () => _logout(context, ref),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Bottom sheet pilihan tema: Terang atau Gelap (tersimpan permanen).
  void _showAppearanceSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => const _AppearanceSheet(),
    );
  }
}

/// Isi bottom sheet "Tampilan".
class _AppearanceSheet extends ConsumerWidget {
  const _AppearanceSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(themeModeProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Tampilan', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _ThemeOption(
                    label: 'Terang',
                    icon: Icons.light_mode_rounded,
                    previewBackground: AppPalette.light.background,
                    previewSurface: AppPalette.light.surface,
                    selected: current == ThemeMode.light,
                    onTap: () => ref.read(themeModeProvider.notifier).setMode(ThemeMode.light),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _ThemeOption(
                    label: 'Gelap',
                    icon: Icons.dark_mode_rounded,
                    previewBackground: AppPalette.dark.background,
                    previewSurface: AppPalette.dark.surface,
                    selected: current == ThemeMode.dark,
                    onTap: () => ref.read(themeModeProvider.notifier).setMode(ThemeMode.dark),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu pilihan tema dengan pratinjau mini dan tanda terpilih.
class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.label,
    required this.icon,
    required this.previewBackground,
    required this.previewSurface,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color previewBackground;
  final Color previewSurface;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.primaryDeep : context.palette.border, width: selected ? 2 : 1),
        ),
        child: Column(
          children: [
            Container(
              height: 74,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: previewBackground, borderRadius: BorderRadius.circular(14)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(height: 10, width: 50, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(5))),
                  const SizedBox(height: 8),
                  Expanded(child: Container(decoration: BoxDecoration(color: previewSurface, borderRadius: BorderRadius.circular(8)))),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18),
                const SizedBox(width: 6),
                Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
                if (selected) ...[
                  const SizedBox(width: 6),
                  const Icon(Icons.check_circle, size: 18, color: AppColors.primaryDeep),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu pengguna: avatar maskot, nama, peran, email, panah ke "Akun Saya".
class _UserCard extends StatelessWidget {
  const _UserCard({required this.user, required this.onTap});

  final AppUser user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final p = context.palette;
    return AppCard(
      color: p.primarySoft,
      onTap: onTap,
      child: Row(
        children: [
          const CircleAvatar(
            radius: 32,
            backgroundColor: AppColors.primary,
            child: Padding(padding: EdgeInsets.all(8), child: MascotImage(pose: MascotPose.helmet, height: 48)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
                  child: Text(user.roleLabel,
                      style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.onPrimary)),
                ),
                const SizedBox(height: 4),
                Text(user.email, overflow: TextOverflow.ellipsis, style: textTheme.bodySmall?.copyWith(color: p.textSecondary)),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: p.textSecondary),
        ],
      ),
    );
  }
}

/// Satu baris menu profil dengan ikon, judul, subjudul, dan panah.
class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isLast = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      children: [
        ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: p.surfaceAlt, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, size: 22),
          ),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
          subtitle: Text(subtitle, style: TextStyle(fontSize: 11, color: p.textSecondary)),
          trailing: Icon(Icons.chevron_right, color: p.textSecondary),
          onTap: onTap,
        ),
        if (!isLast) Divider(height: 1, indent: 68, endIndent: 16, color: p.border),
      ],
    );
  }
}
