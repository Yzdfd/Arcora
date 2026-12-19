import 'package:flutter/material.dart';
import 'package:arcora/core/theme/app_colors.dart';

/// Latar gradasi kuning -> warna latar tema, dipakai halaman login dan splash.
class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final background = context.palette.background;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.gradientTop,
            Color.lerp(AppColors.gradientTop, background, 0.55)!,
            background,
          ],
          stops: const [0, 0.5, 0.85],
        ),
      ),
      child: child,
    );
  }
}
