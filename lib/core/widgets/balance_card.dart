import 'package:flutter/material.dart';
import 'package:arcora/core/theme/app_colors.dart';
import 'package:arcora/core/utils/formatters.dart';

/// Kartu kuning berisi total saldo + ringkasan pemasukan & pengeluaran.
/// Dipakai di Beranda dan Laporan, dengan tombol sembunyikan nominal.
/// Warnanya tetap kuning dengan teks gelap di kedua mode tema (identitas merek).
class BalanceCard extends StatefulWidget {
  const BalanceCard({
    super.key,
    required this.title,
    required this.balance,
    required this.income,
    required this.expense,
    this.footnote,
  });

  /// Judul kartu, mis. "Total Saldo" atau "Estimasi Laba".
  final String title;
  final double balance;
  final double income;
  final double expense;

  /// Teks kecil di bawah kartu (mis. penjelasan rumus).
  final String? footnote;

  @override
  State<BalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<BalanceCard> {
  bool _hidden = false;

  /// Menyembunyikan nominal dengan titik-titik bila mode sembunyi aktif.
  String _money(double v) => _hidden ? 'Rp ••••••' : Formatters.rupiah(v);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const ink = AppColors.onPrimary;
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFC52E), Color(0xFFFFDE7A)],
          ),
          boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.4), blurRadius: 22, offset: const Offset(0, 10))],
        ),
        child: Stack(
          children: [
            // Lingkaran dekoratif transparan di sudut kartu.
            Positioned(right: -30, top: -34, child: _Bubble(size: 130, opacity: 0.22)),
            Positioned(right: 40, bottom: -50, child: _Bubble(size: 110, opacity: 0.16)),
            Padding(
              padding: const EdgeInsets.all(18),
              child: DefaultTextStyle.merge(
                style: const TextStyle(color: ink),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(widget.title, style: textTheme.bodyMedium?.copyWith(color: ink, fontWeight: FontWeight.w600)),
                        const SizedBox(width: 8),
                        InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => setState(() => _hidden = !_hidden),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: Icon(_hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20, color: ink),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: Text(
                        _money(widget.balance),
                        key: ValueKey(_money(widget.balance)),
                        style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, color: ink),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _MiniStat(
                            label: 'Pemasukan',
                            value: _money(widget.income),
                            icon: Icons.arrow_downward,
                            color: AppColors.income,
                            soft: const Color(0xFFDDF7E5),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _MiniStat(
                            label: 'Pengeluaran',
                            value: _money(widget.expense),
                            icon: Icons.arrow_upward,
                            color: AppColors.expense,
                            soft: const Color(0xFFFEE2E2),
                          ),
                        ),
                      ],
                    ),
                    if (widget.footnote != null) ...[
                      const SizedBox(height: 12),
                      Text(widget.footnote!, style: textTheme.labelSmall?.copyWith(color: ink.withValues(alpha: 0.75))),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lingkaran putih transparan untuk hiasan latar kartu.
class _Bubble extends StatelessWidget {
  const _Bubble({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: opacity)),
    );
  }
}

/// Kotak putih kecil di dalam [BalanceCard] untuk satu angka ringkasan.
class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.soft,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          CircleAvatar(radius: 16, backgroundColor: soft, child: Icon(icon, size: 18, color: color)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: textTheme.labelSmall?.copyWith(color: AppColors.onPrimary)),
                Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
