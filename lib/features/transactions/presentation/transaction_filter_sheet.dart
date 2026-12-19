import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:arcora/core/models/enums.dart';
import 'package:arcora/core/widgets/app_button.dart';
import 'package:arcora/core/widgets/app_choice_chip.dart';
import 'package:arcora/features/categories/providers/category_providers.dart';
import 'package:arcora/features/customers/providers/customer_providers.dart';
import 'package:arcora/features/transactions/data/transaction_filter.dart';

/// Membuka bottom sheet filter (jenis, kategori, pelanggan) dan mengembalikan
/// filter baru, atau `null` bila ditutup tanpa menerapkan.
/// Periode dipilih terpisah lewat `DateRangeChip` di layar pemanggil.
Future<TransactionFilter?> showTransactionFilterSheet(
  BuildContext context,
  TransactionFilter current,
) {
  return showModalBottomSheet<TransactionFilter>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _FilterSheet(initial: current),
  );
}

class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet({required this.initial});

  final TransactionFilter initial;

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  late TransactionFilter _filter = widget.initial;

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final customers = ref.watch(customersProvider).valueOrNull ?? const [];
    final visibleCategories =
        categories.where((c) => _filter.type == null || c.type == _filter.type).toList();
    final titleStyle = Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700);

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Text('Filter Transaksi',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 18),
            Text('Jenis', style: titleStyle),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                AppChoiceChip(
                  label: 'Semua',
                  selected: _filter.type == null,
                  onSelected: () => setState(() => _filter = _filter.copyWith(clearType: true, clearCategory: true)),
                ),
                for (final type in TransactionType.values)
                  AppChoiceChip(
                    label: type.label,
                    selected: _filter.type == type,
                    onSelected: () => setState(() => _filter = _filter.copyWith(type: type, clearCategory: true)),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Kategori', style: titleStyle),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                AppChoiceChip(
                  label: 'Semua',
                  selected: _filter.categoryId == null,
                  onSelected: () => setState(() => _filter = _filter.copyWith(clearCategory: true)),
                ),
                for (final c in visibleCategories)
                  AppChoiceChip(
                    label: c.name,
                    selected: _filter.categoryId == c.id,
                    onSelected: () => setState(() => _filter = _filter.copyWith(categoryId: c.id)),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Pelanggan', style: titleStyle),
            const SizedBox(height: 8),
            DropdownMenu<String>(
              expandedInsets: EdgeInsets.zero,
              initialSelection: _filter.customerId ?? '',
              onSelected: (value) => setState(() {
                _filter = (value == null || value.isEmpty)
                    ? _filter.copyWith(clearCustomer: true)
                    : _filter.copyWith(customerId: value);
              }),
              dropdownMenuEntries: [
                const DropdownMenuEntry(value: '', label: 'Semua pelanggan'),
                for (final c in customers) DropdownMenuEntry(value: c.id, label: c.name),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Reset',
                    style: AppButtonStyle.soft,
                    onPressed: () => setState(() => _filter = TransactionFilter(range: _filter.range)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(label: 'Terapkan', onPressed: () => Navigator.pop(context, _filter)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
