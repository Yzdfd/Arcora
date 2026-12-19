import 'package:flutter/material.dart';
import 'package:arcora/core/theme/app_colors.dart';
import 'package:arcora/core/utils/formatters.dart';

/// Pil pemilih periode ("12 Okt 2025 - 12 Nov 2025") yang membuka date range picker.
class DateRangeChip extends StatelessWidget {
  const DateRangeChip({super.key, required this.range, required this.onChanged});

  final DateTimeRange range;

  /// Dipanggil dengan periode baru setelah pengguna memilih.
  final ValueChanged<DateTimeRange> onChanged;

  /// Membuka dialog pemilih rentang tanggal dan meneruskan hasilnya.
  Future<void> _pick(BuildContext context) async {
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: range,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      locale: const Locale('id', 'ID'),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(primary: AppColors.primaryDeep, onPrimary: Colors.white),
        ),
        child: child!,
      ),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _pick(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_outlined, size: 18, color: AppColors.primaryDeep),
            const SizedBox(width: 10),
            Expanded(child: Text(Formatters.dateRange(range), style: Theme.of(context).textTheme.bodyMedium)),
            Icon(Icons.keyboard_arrow_down, color: p.textSecondary),
          ],
        ),
      ),
    );
  }
}
