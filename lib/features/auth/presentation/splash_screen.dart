import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:arcora/app/router.dart';
import 'package:arcora/core/constants/app_constants.dart';
import 'package:arcora/core/providers/supabase_providers.dart';
import 'package:arcora/core/theme/app_colors.dart';
import 'package:arcora/core/widgets/floating_widget.dart';
import 'package:arcora/core/widgets/mascot_image.dart';

/// Splash animasi Arcora (tampil setelah splash bawaan sistem).
///
/// Urutan: (1) lingkaran kuning melebar dari tengah menutupi layar, (2) logo
/// muncul memantul di dalam lencana putih, (3) percikan las memancar dari logo,
/// (4) nama + slogan muncul, (5) maskot naik dari bawah, lalu masuk ke aplikasi.
/// [DITAMBAH v1] Menggantikan splash polos.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with TickerProviderStateMixin {
  /// Total durasi urutan animasi.
  static const Duration _total = Duration(milliseconds: 2900);

  late final AnimationController _intro = AnimationController(vsync: this, duration: _total);
  late final AnimationController _sparks =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat();

  @override
  void initState() {
    super.initState();
    _intro.forward().whenComplete(_goNext);
  }

  @override
  void dispose() {
    _intro.dispose();
    _sparks.dispose();
    super.dispose();
  }

  /// Masuk ke beranda bila sudah login, jika belum ke halaman login.
  void _goNext() {
    if (!mounted) return;
    final loggedIn = ref.read(supabaseProvider).auth.currentSession != null;
    context.go(loggedIn ? AppRoutes.home : AppRoutes.login);
  }

  /// Kurva animasi untuk bagian [begin]-[end] (0..1) dari total durasi.
  Animation<double> _part(double begin, double end, {Curve curve = Curves.easeOutCubic}) {
    return CurvedAnimation(parent: _intro, curve: Interval(begin, end, curve: curve));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final reveal = _part(0.0, 0.42, curve: Curves.easeInOutCubic);
    final logo = _part(0.18, 0.55, curve: Curves.elasticOut);
    final title = _part(0.50, 0.72);
    final tagline = _part(0.62, 0.84);
    final mascot = _part(0.55, 0.92, curve: Curves.easeOutBack);
    final sparkVisible = _part(0.40, 0.55);

    return Scaffold(
      backgroundColor: context.palette.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Lingkaran kuning melebar
          AnimatedBuilder(
            animation: reveal,
            builder: (_, __) => CustomPaint(painter: _RevealPainter(reveal.value)),
          ),
          // 2. Percikan las
          AnimatedBuilder(
            animation: Listenable.merge([_sparks, sparkVisible]),
            builder: (_, __) => CustomPaint(painter: _SparkPainter(_sparks.value, sparkVisible.value)),
          ),
          // 3. Lencana logo
          Align(
            alignment: const Alignment(0, -0.28),
            child: ScaleTransition(
              scale: logo,
              child: Container(
                width: 124,
                height: 124,
                padding: const EdgeInsets.all(26),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 26, offset: const Offset(0, 10))],
                ),
                child: const AppLogo(height: 70),
              ),
            ),
          ),
          // 4. Nama & slogan
          Align(
            alignment: const Alignment(0, 0.14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FadeTransition(
                  opacity: title,
                  child: SlideTransition(
                    position: Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero).animate(title),
                    child: Text(
                      AppConstants.appName,
                      style: textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: AppColors.onPrimary,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                FadeTransition(
                  opacity: tagline,
                  child: Text(
                    AppConstants.workshopName,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.onPrimary.withValues(alpha: 0.75),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // 5. Maskot naik dari bawah
          Align(
            alignment: Alignment.bottomCenter,
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, 0.6), end: Offset.zero).animate(mascot),
              child: FadeTransition(
                opacity: _part(0.55, 0.75),
                child: const Padding(
                  padding: EdgeInsets.only(bottom: 36),
                  child: FloatingWidget(child: MascotImage(pose: MascotPose.welding, height: 230)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Menggambar lingkaran gradasi kuning yang melebar dari titik logo sampai
/// menutupi seluruh layar.
class _RevealPainter extends CustomPainter {
  const _RevealPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final center = Offset(size.width / 2, size.height * 0.36);
    final maxRadius = math.sqrt(size.width * size.width + size.height * size.height);
    final rect = Offset.zero & size;
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFBC0D), Color(0xFFFFD25A), Color(0xFFFFE9A8)],
      ).createShader(rect);
    canvas.drawCircle(center, maxRadius * progress, paint);
  }

  @override
  bool shouldRepaint(_RevealPainter old) => old.progress != progress;
}

/// Menggambar percikan las yang memancar keluar dari logo secara berulang.
class _SparkPainter extends CustomPainter {
  const _SparkPainter(this.loop, this.visibility);

  /// Posisi dalam siklus 0..1 yang berulang.
  final double loop;

  /// Seberapa terlihat percikan (0 = tersembunyi).
  final double visibility;

  static const int _count = 14;

  @override
  void paint(Canvas canvas, Size size) {
    if (visibility <= 0) return;
    final center = Offset(size.width / 2, size.height * 0.36);
    for (var i = 0; i < _count; i++) {
      final angle = i * 2 * math.pi / _count + (i % 3) * 0.12;
      final phase = (loop + i / _count) % 1.0;
      final start = 72 + phase * 54;
      final length = 6 + (1 - phase) * 14;
      final direction = Offset(math.cos(angle), math.sin(angle));
      final paint = Paint()
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round
        ..color = (i.isEven ? AppColors.primaryDeep : Colors.white).withValues(alpha: (1 - phase) * visibility);
      canvas.drawLine(center + direction * start, center + direction * (start + length), paint);
    }
  }

  @override
  bool shouldRepaint(_SparkPainter old) => old.loop != loop || old.visibility != visibility;
}
