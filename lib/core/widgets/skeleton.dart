import 'package:flutter/material.dart';
import 'package:arcora/core/theme/app_colors.dart';

/// Efek kilau (shimmer) yang menyapu anak-anaknya. Anak harus berupa bentuk
/// berwarna solid (mis. [SkeletonBox]); warnanya diganti gradasi bergerak.
/// [DITAMBAH v1] Pengganti spinner pada semua tampilan loading.
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child});

  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final base = p.surfaceAlt;
    final highlight = Color.lerp(p.surfaceAlt, p.surface, context.isDark ? 0.35 : 0.85)!;
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (rect) => LinearGradient(
            colors: [base, highlight, base],
            stops: const [0.3, 0.5, 0.7],
            transform: _SlideGradient(-1 + 3 * _controller.value),
          ).createShader(rect),
          child: child,
        );
      },
    );
  }
}

/// Menggeser gradasi horizontal sejauh [slide] x lebar area.
class _SlideGradient extends GradientTransform {
  const _SlideGradient(this.slide);

  final double slide;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * slide, 0, 0);
}

/// Kotak abu-abu pengganti konten yang sedang dimuat. Harus berada di dalam [Shimmer].
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, this.height = 14, this.radius = 8, this.circle = false});

  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: circle ? height : width,
      height: height,
      decoration: BoxDecoration(
        color: context.palette.surfaceAlt,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius),
      ),
    );
  }
}

/// Kerangka satu baris daftar: ikon bulat, dua baris teks, dan nominal.
class SkeletonTile extends StatelessWidget {
  const SkeletonTile({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border),
      ),
      child: const Row(
        children: [
          SkeletonBox(height: 44, circle: true),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 150, height: 13),
                SizedBox(height: 8),
                SkeletonBox(width: 100, height: 10),
              ],
            ),
          ),
          SkeletonBox(width: 64, height: 13),
        ],
      ),
    );
  }
}

/// Daftar kerangka dengan efek kilau; tampilan loading bawaan untuk daftar.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.itemCount = 7, this.padding = const EdgeInsets.all(16)});

  final int itemCount;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: padding,
        itemCount: itemCount,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, __) => const SkeletonTile(),
      ),
    );
  }
}

/// Kerangka sebuah kartu besar (mis. kartu saldo atau grafik).
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key, this.height = 140});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Shimmer(child: SkeletonBox(height: height, radius: 22));
  }
}

/// Beberapa kerangka baris yang ditumpuk (tanpa scroll) untuk area kecil, mis. di beranda.
class SkeletonTiles extends StatelessWidget {
  const SkeletonTiles({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Column(
        children: [
          for (var i = 0; i < count; i++) ...[
            const SkeletonTile(),
            if (i != count - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
