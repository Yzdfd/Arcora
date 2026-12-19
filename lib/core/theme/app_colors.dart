import 'package:flutter/material.dart';

/// Warna merek & semantik Arcora yang SAMA di mode terang maupun gelap.
/// Warna yang berubah menurut tema ada di [AppPalette] (akses: `context.palette`).
abstract final class AppColors {
  // Brand (dari logo: kuning & abu gelap)
  static const Color primary = Color(0xFFFFC52E);
  static const Color primaryDeep = Color(0xFFE5951F);
  static const Color gradientTop = Color(0xFFFFBC0D);
  static const Color dark = Color(0xFF2D3140);

  /// Warna teks di atas permukaan kuning (tombol, FAB, kartu saldo) - selalu gelap.
  static const Color onPrimary = Color(0xFF1B1F2A);

  /// Alias lama untuk [onPrimary].
  static const Color textPrimary = onPrimary;

  // Semantik keuangan
  static const Color income = Color(0xFF16A34A);
  static const Color expense = Color(0xFFEF4444);
  static const Color warning = Color(0xFFB7791F);

  /// Urutan warna grafik donut kategori.
  static const List<Color> chart = [
    Color(0xFFFFC52E),
    Color(0xFF6B7280),
    Color(0xFF2D3140),
    Color(0xFFE5951F),
    Color(0xFFD1D5DB),
    Color(0xFF9CA3AF),
  ];
}

/// Palet yang berubah menurut mode tema (terang / gelap), didaftarkan sebagai
/// `ThemeExtension`. Pakai lewat `context.palette.surface`, dst.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.primarySoft,
    required this.incomeSoft,
    required this.expenseSoft,
    required this.warningSoft,
    required this.shadow,
  });

  final Color background;

  /// Latar kartu / sheet / input.
  final Color surface;

  /// Latar kotak abu (kategori tak terpilih, bilah judul, skeleton).
  final Color surfaceAlt;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;

  /// Kuning pucat (kartu profil, highlight).
  final Color primarySoft;
  final Color incomeSoft;
  final Color expenseSoft;
  final Color warningSoft;
  final Color shadow;

  static const AppPalette light = AppPalette(
    background: Color(0xFFF7F7FB),
    surface: Colors.white,
    surfaceAlt: Color(0xFFEDEDF2),
    border: Color(0xFFE6E7EC),
    textPrimary: Color(0xFF1B1F2A),
    textSecondary: Color(0xFF6B7280),
    primarySoft: Color(0xFFFFF3CF),
    incomeSoft: Color(0xFFDDF7E5),
    expenseSoft: Color(0xFFFEE2E2),
    warningSoft: Color(0xFFFFF1C2),
    shadow: Color(0x14101828),
  );

  static const AppPalette dark = AppPalette(
    background: Color(0xFF13151B),
    surface: Color(0xFF1D2028),
    surfaceAlt: Color(0xFF2A2E39),
    border: Color(0xFF353A47),
    textPrimary: Color(0xFFF3F4F6),
    textSecondary: Color(0xFFA0A6B4),
    primarySoft: Color(0xFF3B3320),
    incomeSoft: Color(0xFF173A26),
    expenseSoft: Color(0xFF42201F),
    warningSoft: Color(0xFF3F3417),
    shadow: Color(0x40000000),
  );

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? primarySoft,
    Color? incomeSoft,
    Color? expenseSoft,
    Color? warningSoft,
    Color? shadow,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      primarySoft: primarySoft ?? this.primarySoft,
      incomeSoft: incomeSoft ?? this.incomeSoft,
      expenseSoft: expenseSoft ?? this.expenseSoft,
      warningSoft: warningSoft ?? this.warningSoft,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      surfaceAlt: mix(surfaceAlt, other.surfaceAlt),
      border: mix(border, other.border),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      primarySoft: mix(primarySoft, other.primarySoft),
      incomeSoft: mix(incomeSoft, other.incomeSoft),
      expenseSoft: mix(expenseSoft, other.expenseSoft),
      warningSoft: mix(warningSoft, other.warningSoft),
      shadow: mix(shadow, other.shadow),
    );
  }
}

/// Pintasan `context.palette` & `context.isDark`.
extension AppPaletteContext on BuildContext {
  /// Palet warna sesuai tema yang sedang aktif.
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;

  /// True bila mode gelap aktif.
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
