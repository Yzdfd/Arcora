import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:arcora/app/data_refresh.dart';
import 'package:arcora/core/theme/app_colors.dart';
import 'package:arcora/core/utils/formatters.dart';
import 'package:arcora/core/widgets/app_card.dart';
import 'package:arcora/core/widgets/app_dialogs.dart';
import 'package:arcora/core/widgets/async_body.dart';
import 'package:arcora/core/widgets/empty_state.dart';
import 'package:arcora/core/widgets/fade_slide_in.dart';
import 'package:arcora/features/customers/data/customer.dart';
import 'package:arcora/features/customers/presentation/customer_form_sheet.dart';
import 'package:arcora/features/customers/providers/customer_providers.dart';

/// Layar kelola pelanggan (CRUD): cari, tambah, ubah, hapus.
class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  String _query = '';

  /// Menghapus pelanggan setelah konfirmasi, dengan peringatan efek CASCADE.
  Future<void> _delete(Customer customer) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus pelanggan?',
      message: '${customer.name} akan dihapus PERMANEN beserta seluruh pesanannya. '
          'Transaksi kas yang pernah tercatat tetap tersimpan.',
    );
    if (!ok) return;
    try {
      await ref.read(customerRepositoryProvider).delete(customer.id);
      invalidateFinanceData(ref);
      if (mounted) showAppSnackBar(context, 'Pelanggan dihapus');
    } catch (error) {
      if (mounted) showErrorSnackBar(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final customers = ref.watch(customersProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Pelanggan')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showCustomerFormSheet(context),
        icon: const Icon(Icons.person_add_alt_1_outlined),
        label: const Text('Tambah', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: const InputDecoration(
                hintText: 'Cari pelanggan...',
                prefixIcon: Icon(Icons.search),
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          Expanded(
            child: AsyncBody(
              value: customers,
              onRetry: () => ref.invalidate(customersProvider),
              builder: (all) {
                final list = all.where((c) => c.name.toLowerCase().contains(_query)).toList();
                if (list.isEmpty) {
                  return const EmptyState(
                    title: 'Belum ada pelanggan',
                    subtitle: 'Tambahkan pelanggan agar bisa membuat pesanan.',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () => ref.refresh(customersProvider.future),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) => FadeSlideIn(
                      index: i,
                      child: _CustomerCard(
                        customer: list[i],
                        onEdit: () => showCustomerFormSheet(context, existing: list[i]),
                        onDelete: () => _delete(list[i]),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu satu pelanggan dengan menu ubah/hapus.
class _CustomerCard extends StatelessWidget {
  const _CustomerCard({required this.customer, required this.onEdit, required this.onDelete});

  final Customer customer;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final hasAddress = customer.address != null && customer.address!.isNotEmpty;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      radius: 18,
      onTap: onEdit,
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: p.primarySoft,
            child: Text(customer.initial, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primaryDeep)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(customer.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(Icons.chat_outlined, size: 13, color: p.textSecondary),
                    const SizedBox(width: 4),
                    Text(Formatters.displayPhone(customer.phone),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: p.textSecondary)),
                  ],
                ),
                if (hasAddress)
                  Text(customer.address!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: p.textSecondary)),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (v) => v == 'edit' ? onEdit() : onDelete(),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Ubah')),
              PopupMenuItem(value: 'delete', child: Text('Hapus')),
            ],
          ),
        ],
      ),
    );
  }
}
