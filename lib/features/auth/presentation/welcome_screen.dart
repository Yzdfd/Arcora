import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/gradient_background.dart';
import '../../../core/widgets/mascot_image.dart';

/// Halaman sambutan: logo, maskot mengelas, slogan, serta tombol Login / Create account.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 24),
                const AppLogo(height: 44),
                const SizedBox(height: 8),
                Text(
                  AppConstants.appName,
                  style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                const MascotImage(pose: MascotPose.welding, height: 280),
                const Spacer(),
                Text(
                  AppConstants.tagline,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: 'Login',
                  style: AppButtonStyle.accent,
                  onPressed: () => context.push(AppRoutes.login),
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: 'Buat Akun Owner',
                  style: AppButtonStyle.soft,
                  onPressed: () => context.push('/register'),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
