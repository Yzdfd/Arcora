import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:arcora/app/router.dart';
import 'package:arcora/core/theme/app_colors.dart';
import 'package:arcora/core/widgets/app_card.dart';
import 'package:arcora/core/widgets/app_dialogs.dart';
import 'package:arcora/core/widgets/async_body.dart';
import 'package:arcora/core/widgets/fade_slide_in.dart';
import 'package:arcora/features/auth/data/app_user.dart';
import 'package:arcora/features/auth/providers/auth_providers.dart';
import 'package:arcora/features/users/providers/user_providers.dart';

/// Kelola pengguna (khusus owner): lihat, tambah, ubah, dan hapus akun admin.
/// [DIUBAH v1] Sebelumnya hanya daftar + tambah; kini CRUD penuh.
class UsersScreen extends ConsumerWidget {
  const UsersScreen({super.key});

  /// Menghapus admin setelah konfirmasi lalu memuat ulang daftar.
  Future<void> _delete(BuildContext context, WidgetRef ref, AppUser user) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus admin?',
      message: 'Akun ${user.name} akan dihapus permanen dan tidak bisa login lagi. '
          'Admin yang sudah mencatat transaksi tidak dapat dihapus.',
    );
    if (!ok) return;
    try {
      await ref.read(userRepositoryProvider).deleteAdmin(user.id);
      ref.invalidate(usersProvider);
      if (context.mounted) showAppSnackBar(context, 'Admin dihapus');
    } catch (error) {
      if (context.mounted) showErrorSnackBar(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentProfileProvider).valueOrNull;
    final users = ref.watch(usersProvider);
    final p = context.palette;

    if (me != null && !me.isOwner) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kelola Pengguna')),
        body: const Center(child: Text('Hanya owner yang dapat mengelola pengguna.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Pengguna')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.userForm),
        icon: const Icon(Icons.person_add_alt_1_outlined),
        label: const Text('Tambah Admin'),
      ),
      body: AsyncBody(
        value: users,
        onRetry: () => ref.invalidate(usersProvider),
        builder: (list) => RefreshIndicator(
          onRefresh: () => ref.refresh(usersProvider.future),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final u = list[i];
              final isMe = u.id == me?.id;
              return FadeSlideIn(
                index: i,
                child: AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: u.isOwner ? AppColors.primary : p.primarySoft,
                        child: Text(
                          u.name.isEmpty ? '?' : u.name.substring(0, 1).toUpperCase(),
                          style: TextStyle(fontWeight: FontWeight.w800, color: u.isOwner ? AppColors.onPrimary : p.textPrimary),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(isMe ? '${u.name} (Anda)' : u.name,
                                maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w700)),
                            Text(u.email, maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: p.textSecondary)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: u.isOwner ? p.primarySoft : p.surfaceAlt,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(u.roleLabel, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                      ),
                      if (!u.isOwner)
                        PopupMenuButton<String>(
                          onSelected: (v) => v == 'edit'
                              ? context.push(AppRoutes.userForm, extra: u)
                              : _delete(context, ref, u),
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'edit', child: Text('Ubah')),
                            PopupMenuItem(value: 'delete', child: Text('Hapus')),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
