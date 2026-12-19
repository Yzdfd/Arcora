import 'package:flutter/material.dart';
import 'package:arcora/core/theme/app_colors.dart';

/// Kartu standar Arcora: permukaan sesuai tema, border tipis, dan bayangan lembut.
/// Dipakai di hampir semua layar agar tampilan seragam. Bila [onTap] diisi,
/// kartu menampilkan efek sentuhan.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
    this.radius = 20,
    this.bordered = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// Warna latar kustom (mis. kuning pucat). Bawaan: permukaan tema.
  final Color? color;
  final double radius;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final shape = BorderRadius.circular(radius);
    return Container(
      decoration: BoxDecoration(
        color: color ?? p.surface,
        borderRadius: shape,
        border: bordered ? Border.all(color: p.border) : null,
        boxShadow: [BoxShadow(color: p.shadow, blurRadius: 16, offset: const Offset(0, 5))],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: shape,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
