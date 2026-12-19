import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/router.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_dialogs.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/mascot_image.dart';
import '../data/auth_repository.dart';
import 'auth_scaffold.dart';
import '../providers/auth_providers.dart';

/// Layar registrasi akun OWNER (admin dibuat oleh owner lewat menu Kelola Pengguna).
///
/// [DIUBAH] Kolom "Phone Number" pada desain dijadikan opsional dan disimpan
/// di metadata akun Supabase, karena tabel `pengguna` pada dokumentasi database
/// tidak memiliki kolom nomor HP.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  /// Mengirim data registrasi. Bila Supabase meminta konfirmasi email,
  /// pengguna diarahkan ke halaman login setelah melihat pemberitahuan.
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(authRepositoryProvider).registerOwner(
            name: _nameController.text,
            email: _emailController.text,
            password: _passwordController.text,
            phone: _phoneController.text,
          );
      if (!mounted) return;
      showAppSnackBar(context, 'Registrasi berhasil. Silakan login.');
      context.go(AppRoutes.login);
    } catch (error) {
      if (mounted) showErrorSnackBar(context, error);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      pose: MascotPose.tablet,
      title: 'Buat Akun Owner',
      subtitle: 'Siap membangun usaha yang lebih kuat? Mulai catat keuangan bengkel Anda.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: _nameController,
              hint: 'Nama Lengkap',
              textInputAction: TextInputAction.next,
              prefixIcon: Icons.person_outline,
              validator: (v) => Validators.required(v, 'Nama'),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _emailController,
              hint: 'Alamat Email',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              prefixIcon: Icons.mail_outline,
              validator: Validators.email,
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _phoneController,
              hint: 'Nomor HP (opsional)',
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              prefixIcon: Icons.phone_outlined,
              validator: Validators.optionalPhone,
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _passwordController,
              hint: 'Password',
              isPassword: true,
              textInputAction: TextInputAction.next,
              prefixIcon: Icons.lock_outline,
              validator: Validators.password,
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _confirmController,
              hint: 'Konfirmasi Password',
              isPassword: true,
              textInputAction: TextInputAction.done,
              prefixIcon: Icons.lock_outline,
              validator: (v) => Validators.confirmPassword(v, _passwordController.text),
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Buat Akun',
              style: AppButtonStyle.accent,
              isLoading: _isLoading,
              onPressed: _submit,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Sudah punya akun? '),
                GestureDetector(
                  onTap: () => context.pushReplacement(AppRoutes.login),
                  child: const Text('Login', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
