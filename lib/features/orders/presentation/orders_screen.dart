import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:arcora/app/router.dart';
import 'package:arcora/core/widgets/app_choice_chip.dart';
import 'package:arcora/core/widgets/async_body.dart';
import 'package:arcora/core/widgets/empty_state.dart';
import 'package:arcora/core/widgets/fade_slide_in.dart';
import 'package:arcora/core/widgets/mascot_image.dart';
import 'package:arcora/features/orders/data/order.dart';
import 'package:arcora/features/orders/presentation/widgets/order_card.dart';
import 'package:arcora/features/orders/providers/order_providers.dart';

/// Layar "Invoice / Pesanan": cari, saring status bayar, lihat daftar.
///
/// [DIUBAH] Desain memakai status Paid / Pending / Overdue. Tabel `pesanan` tidak
/// punya tanggal jatuh tempo, sehingga status "Overdue" belum bisa dihitung dan
/// diganti dua status yang tersedia di database: Lunas & Belum Lunas.
class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

/// Pilihan saringan status pembayaran.
enum _PaymentFilter { all, unpaid, paid }

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  String _query = '';
  _PaymentFilter _filter = _PaymentFilter.all;

  /// Menerapkan pencarian (pekerjaan/pelanggan/kode) dan saringan status.
  List<Order> _apply(List<Order> all) {
    return all.where((o) {
      final matchesFilter = switch (_filter) {
        _PaymentFilter.all => true,
        _PaymentFilter.unpaid => !o.isPaidOff,
        _PaymentFilter.paid => o.isPaidOff,
      };
      final q = _query.toLowerCase();
      final matchesQuery = q.isEmpty ||
          o.jobName.toLowerCase().contains(q) ||
          o.customerName.toLowerCase().contains(q) ||
          o.invoiceNumber.toLowerCase().contains(q);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(ordersProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Invoice / Pesanan')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.orderForm),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Buat Pesanan', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              children: [
                TextField(
                  onChanged: (v) => setState(() => _query = v.trim()),
                  decoration: const InputDecoration(
                    hintText: 'Cari pesanan / pelanggan...',
                    prefixIcon: Icon(Icons.search),
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final (value, label) in const [
                      (_PaymentFilter.all, 'Semua'),
                      (_PaymentFilter.unpaid, 'Belum Lunas'),
                      (_PaymentFilter.paid, 'Lunas'),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: AppChoiceChip(
                          label: label,
                          selected: _filter == value,
                          onSelected: () => setState(() => _filter = value),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: AsyncBody(
              value: orders,
              onRetry: () => ref.invalidate(ordersProvider),
              builder: (all) {
                final list = _apply(all);
                if (list.isEmpty) {
                  return const EmptyState(
                    title: 'Belum ada pesanan',
                    subtitle: 'Tekan "Buat Pesanan" untuk mencatat pekerjaan baru.',
                    pose: MascotPose.wrench,
                  );
                }
                return RefreshIndicator(
                  onRefresh: () => ref.refresh(ordersProvider.future),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) => FadeSlideIn(
                      index: i,
                      child: OrderCard(
                        order: list[i],
                        onTap: () => context.push(AppRoutes.orderDetail(list[i].id)),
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
