import 'package:flutter/material.dart';
import 'package:arcora/core/theme/app_colors.dart';

/// Jenis warna label status.
enum StatusKind { paid, pending }

/// Label status kecil berbentuk pil (Lunas, Belum Lunas, Tercatat, dll.)
/// yang warnanya mengikuti tema terang/gelap.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.kind});

  /// Chip hijau untuk status "Lunas" / "Tercatat".
  const StatusChip.paid({super.key, String text = 'Lunas'})
      : label = text,
        kind = StatusKind.paid;

  /// Chip kuning untuk status "Belum Lunas".
  const StatusChip.pending({super.key, String text = 'Belum Lunas'})
      : label = text,
        kind = StatusKind.pending;

  final String label;
  final StatusKind kind;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isPaid = kind == StatusKind.paid;
    final background = isPaid ? p.incomeSoft : p.warningSoft;
    final foreground = isPaid ? AppColors.income : (context.isDark ? AppColors.primary : AppColors.warning);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: foreground)),
    );
  }
}
