import 'package:flutter/material.dart';
import 'package:arcora/core/theme/app_colors.dart';

/// Varian tampilan tombol utama aplikasi.
enum AppButtonStyle {
  /// Kuning - aksi utama (Simpan, Tambah).
  primary,

  /// Oranye tua - tombol Login pada desain.
  accent,

  /// Kuning pucat - aksi sekunder (Ubah).
  soft,

  /// Merah pucat - aksi berbahaya (Hapus).
  danger,
}

/// Tombol lebar penuh dengan indikator loading, dipakai di seluruh layar.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.style = AppButtonStyle.primary,
  });

  final String label;

  /// Aksi saat ditekan. `null` membuat tombol nonaktif.
  final VoidCallback? onPressed;

  /// Saat true tombol menampilkan spinner dan tidak bisa ditekan.
  final bool isLoading;
  final IconData? icon;
  final AppButtonStyle style;

  /// Pasangan warna (latar, teks) tiap varian; varian lembut mengikuti tema.
  (Color, Color) _colors(BuildContext context) {
    final p = context.palette;
    return switch (style) {
      AppButtonStyle.primary => (AppColors.primary, AppColors.onPrimary),
      AppButtonStyle.accent => (AppColors.primaryDeep, Colors.white),
      AppButtonStyle.soft => (p.primarySoft, context.isDark ? AppColors.primary : AppColors.onPrimary),
      AppButtonStyle.danger => (p.expenseSoft, AppColors.expense),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = _colors(context);
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        disabledBackgroundColor: background.withValues(alpha: 0.6),
        minimumSize: const Size.fromHeight(54),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: isLoading
            ? SizedBox(
                key: const ValueKey('loading'),
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2.4, color: foreground),
              )
            : Row(
                key: const ValueKey('label'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
                  Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
                ],
              ),
      ),
    );
  }
}
