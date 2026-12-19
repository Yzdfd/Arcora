import 'package:flutter/material.dart';
import 'package:arcora/core/theme/app_colors.dart';

/// Chip pilihan tunggal bergaya Arcora: kuning saat terpilih dengan teks selalu
/// terbaca (gelap di atas kuning) di mode terang maupun gelap.
/// [DITAMBAH v1] Menggantikan `ChoiceChip` yang diulang di banyak layar.
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = selected ? AppColors.onPrimary : p.textPrimary;
    return ChoiceChip(
      label: Text(label),
      avatar: icon == null ? null : Icon(icon, size: 18, color: fg),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onSelected(),
      selectedColor: AppColors.primary,
      backgroundColor: p.surface,
      side: BorderSide(color: selected ? AppColors.primary : p.border),
      labelStyle: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
