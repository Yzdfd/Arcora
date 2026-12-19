import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:arcora/core/theme/app_colors.dart';
import 'package:arcora/core/utils/formatters.dart';
import 'package:arcora/features/reports/domain/report_calculator.dart';

/// Kartu putih pembungkus grafik dengan judul.
class ChartCard extends StatelessWidget {
  const ChartCard({super.key, required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.palette.border),
        boxShadow: [BoxShadow(color: context.palette.shadow, blurRadius: 16, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

/// Grafik batang berpasangan pemasukan (hijau) vs pengeluaran (merah) per kelompok waktu.
class IncomeExpenseBarChart extends StatelessWidget {
  const IncomeExpenseBarChart({super.key, required this.buckets});

  final List<ChartBucket> buckets;

  @override
  Widget build(BuildContext context) {
    final maxValue = buckets.fold<double>(0, (m, b) => [m, b.income, b.expense].reduce((a, c) => a > c ? a : c));
    final maxY = maxValue == 0 ? 1.0 : maxValue * 1.2;

    // Lebar minimal per kelompok agar grafik dengan banyak batang bisa digulir.
    final width = (buckets.length * 56.0).clamp(280.0, double.infinity);

    return SizedBox(
      height: 220,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: width,
          child: BarChart(
            BarChartData(
              maxY: maxY,
              alignment: BarChartAlignment.spaceAround,
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                drawVerticalLine: false,
                horizontalInterval: maxY / 4,
                getDrawingHorizontalLine: (_) => FlLine(color: context.palette.border, strokeWidth: 1),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 46,
                    interval: maxY / 4,
                    getTitlesWidget: (value, meta) => Text(
                      value == 0 ? '0' : Formatters.compact(value),
                      style: TextStyle(fontSize: 10, color: context.palette.textSecondary),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    getTitlesWidget: (value, meta) {
                      final i = value.toInt();
                      if (i < 0 || i >= buckets.length) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(buckets[i].label,
                            style: TextStyle(fontSize: 10, color: context.palette.textSecondary)),
                      );
                    },
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, groupIndex, rod, rodIndex) => BarTooltipItem(
                    Formatters.rupiah(rod.toY),
                    const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              barGroups: [
                for (var i = 0; i < buckets.length; i++)
                  BarChartGroupData(
                    x: i,
                    barsSpace: 4,
                    barRods: [
                      BarChartRodData(
                        toY: buckets[i].income,
                        color: AppColors.income,
                        width: 12,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                      BarChartRodData(
                        toY: buckets[i].expense,
                        color: AppColors.expense,
                        width: 12,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Legenda kecil berwarna (titik + teks).
class LegendDot extends StatelessWidget {
  const LegendDot({super.key, required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

/// Donut proporsi kategori + legenda persentase (desain "Expense Breakdown").
class CategoryDonut extends StatelessWidget {
  const CategoryDonut({super.key, required this.shares, required this.total, required this.centerLabel});

  final List<CategoryShare> shares;
  final double total;
  final String centerLabel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        SizedBox(
          width: 140,
          height: 140,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 3,
                  centerSpaceRadius: 46,
                  sections: [
                    for (var i = 0; i < shares.length; i++)
                      PieChartSectionData(
                        value: shares[i].amount,
                        color: AppColors.chart[i % AppColors.chart.length],
                        radius: 22,
                        showTitle: false,
                      ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(Formatters.compact(total),
                      style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
                  Text(centerLabel, style: textTheme.labelSmall),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            children: [
              for (var i = 0; i < shares.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.chart[i % AppColors.chart.length],
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(shares[i].name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600)),
                            Text(Formatters.rupiah(shares[i].amount),
                                style: textTheme.labelSmall?.copyWith(color: context.palette.textSecondary)),
                          ],
                        ),
                      ),
                      Text('${shares[i].percent.round()}%',
                          style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
