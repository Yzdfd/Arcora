import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:arcora/core/constants/app_constants.dart';
import 'package:arcora/core/theme/app_colors.dart';
import 'package:arcora/core/utils/validators.dart';
import 'package:arcora/core/widgets/app_button.dart';
import 'package:arcora/core/widgets/app_dialogs.dart';
import 'package:arcora/core/widgets/app_text_field.dart';
import 'package:arcora/core/widgets/fade_slide_in.dart';
import 'package:arcora/core/widgets/floating_widget.dart';
import 'package:arcora/core/widgets/gradient_background.dart';
import 'package:arcora/core/widgets/mascot_image.dart';
import 'package:arcora/features/auth/providers/auth_providers.dart';

/// Layar login owner & admin.
///
/// [DIUBAH v1] Tampilan baru: hero gradasi kuning dengan maskot melayang dan
/// lembar form membulat. Tombol "Buat Akun" dihapus karena aplikasi dipakai satu
/// bengkel; akun dibuat oleh owner (admin) atau lewat dashboard Supabase (owner).
/// Role dibaca dari database setelah login (lihat `AuthRepository.signIn`).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Memvalidasi form lalu login. Navigasi ke beranda ditangani otomatis oleh
  /// redirect router begitu sesi login terbentuk.
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);
    try {
      await ref.read(authRepositoryProvider).signIn(
            email: _emailController.text,
            password: _passwordController.text,
          );
    } catch (error) {
      if (mounted) showErrorSnackBar(context, error);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final p = context.palette;
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      // ===== Hero: logo, nama, maskot =====
                      Expanded(
                        child: FadeSlideIn(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(height: 16),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 12)],
                                    ),
                                    child: const AppLogo(height: 26),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    AppConstants.appName,
                                    style: textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.onPrimary,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              const FloatingWidget(child: MascotImage(pose: MascotPose.tablet, height: 190)),
                            ],
                          ),
                        ),
                      ),
                      // ===== Lembar form =====
                      FadeSlideIn(
                        index: 2,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
                            boxShadow: [BoxShadow(color: p.shadow, blurRadius: 24, offset: const Offset(0, -6))],
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text('Selamat Datang Kembali!',
                                    style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                                const SizedBox(height: 4),
                                Text(
                                  'Masuk untuk mengelola keuangan bengkel Anda.',
                                  style: textTheme.bodySmall?.copyWith(color: p.textSecondary),
                                ),
                                const SizedBox(height: 22),
                                AppTextField(
                                  controller: _emailController,
                                  hint: 'Email',
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  prefixIcon: Icons.mail_outline,
                                  validator: Validators.email,
                                ),
                                const SizedBox(height: 14),
                                AppTextField(
                                  controller: _passwordController,
                                  hint: 'Password',
                                  isPassword: true,
                                  textInputAction: TextInputAction.done,
                                  prefixIcon: Icons.lock_outline,
                                  validator: (v) => Validators.required(v, 'Password'),
                                ),
                                const SizedBox(height: 24),
                                AppButton(
                                  label: 'Masuk',
                                  icon: Icons.arrow_forward_rounded,
                                  isLoading: _isLoading,
                                  onPressed: _submit,
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.verified_user_outlined, size: 16, color: p.textSecondary),
                                    const SizedBox(width: 6),
                                    Text('Khusus pengelola bengkel',
                                        style: textTheme.labelMedium?.copyWith(color: p.textSecondary)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
