import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:arcora/core/theme/app_colors.dart';
import 'package:arcora/core/utils/validators.dart';
import 'package:arcora/core/widgets/app_button.dart';
import 'package:arcora/core/widgets/app_card.dart';
import 'package:arcora/core/widgets/app_dialogs.dart';
import 'package:arcora/core/widgets/app_text_field.dart';
import 'package:arcora/core/widgets/async_body.dart';
import 'package:arcora/core/widgets/mascot_image.dart';
import 'package:arcora/core/widgets/skeleton.dart';
import 'package:arcora/features/auth/data/app_user.dart';
import 'package:arcora/features/auth/providers/auth_providers.dart';
import 'package:arcora/features/users/providers/user_providers.dart';

/// "Akun Saya": setiap pengguna dapat melihat dan mengubah nama, email, dan
/// password-nya sendiri. Peran hanya tampil (terkunci) dan tidak bisa diubah.
/// [DITAMBAH v1] Menggantikan sheet "Informasi Akun" yang hanya-baca dan dialog "Keamanan".
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Akun Saya')),
      body: AsyncBody(
        value: profile,
        loading: const Padding(padding: EdgeInsets.all(16), child: SkeletonCard(height: 300)),
        onRetry: () => ref.invalidate(currentProfileProvider),
        builder: (user) => user == null
            ? const Center(child: Text('Profil tidak ditemukan.'))
            : _AccountForm(user: user),
      ),
    );
  }
}

/// Isi layar akun: kartu identitas, form data, dan form password.
class _AccountForm extends ConsumerStatefulWidget {
  const _AccountForm({required this.user});

  final AppUser user;

  @override
  ConsumerState<_AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends ConsumerState<_AccountForm> {
  final _profileKey = GlobalKey<FormState>();
  final _passwordKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.user.name);
  late final _emailController = TextEditingController(text: widget.user.email);
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _savingProfile = false;
  bool _savingPassword = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  /// Menyimpan nama & email lewat Edge Function (peran dipaksa tetap di server).
  Future<void> _saveProfile() async {
    if (!_profileKey.currentState!.validate()) return;
    setState(() => _savingProfile = true);
    try {
      final emailChanged = _emailController.text.trim() != widget.user.email;
      await ref.read(userRepositoryProvider).updateSelf(
            name: _nameController.text,
            email: _emailController.text,
          );
      ref.invalidate(currentProfileProvider);
      ref.invalidate(usersProvider);
      if (!mounted) return;
      showAppSnackBar(
        context,
        emailChanged ? 'Tersimpan. Gunakan email baru saat login berikutnya.' : 'Data akun diperbarui',
      );
    } catch (error) {
      if (mounted) showErrorSnackBar(context, error);
    } finally {
      if (mounted) setState(() => _savingProfile = false);
    }
  }

  /// Mengganti password akun yang sedang login.
  Future<void> _savePassword() async {
    if (!_passwordKey.currentState!.validate()) return;
    setState(() => _savingPassword = true);
    try {
      await ref.read(authRepositoryProvider).changePassword(_passwordController.text);
      _passwordController.clear();
      _confirmController.clear();
      if (mounted) showAppSnackBar(context, 'Password berhasil diubah');
    } catch (error) {
      if (mounted) showErrorSnackBar(context, error);
    } finally {
      if (mounted) setState(() => _savingPassword = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppCard(
          color: p.primarySoft,
          child: Row(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: AppColors.primary,
                child: const Padding(padding: EdgeInsets.all(8), child: MascotImage(pose: MascotPose.helmet, height: 50)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.user.name, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.lock_outline, size: 14, color: p.textSecondary),
                        const SizedBox(width: 4),
                        Text('Peran: ${widget.user.roleLabel} (tidak bisa diubah)',
                            style: textTheme.bodySmall?.copyWith(color: p.textSecondary)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Form(
            key: _profileKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Data Akun', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _nameController,
                  label: 'Nama Lengkap',
                  prefixIcon: Icons.person_outline,
                  textInputAction: TextInputAction.next,
                  validator: (v) => Validators.required(v, 'Nama'),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _emailController,
                  label: 'Email',
                  prefixIcon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                const SizedBox(height: 20),
                AppButton(label: 'Simpan Data', isLoading: _savingProfile, onPressed: _saveProfile),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Form(
            key: _passwordKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Ubah Password', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _passwordController,
                  label: 'Password Baru',
                  isPassword: true,
                  prefixIcon: Icons.lock_outline,
                  textInputAction: TextInputAction.next,
                  validator: Validators.password,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _confirmController,
                  label: 'Konfirmasi Password',
                  isPassword: true,
                  prefixIcon: Icons.lock_outline,
                  validator: (v) => Validators.confirmPassword(v, _passwordController.text),
                ),
                const SizedBox(height: 20),
                AppButton(
                  label: 'Ubah Password',
                  style: AppButtonStyle.soft,
                  isLoading: _savingPassword,
                  onPressed: _savePassword,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
