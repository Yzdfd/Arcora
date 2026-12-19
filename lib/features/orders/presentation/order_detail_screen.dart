import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:arcora/app/data_refresh.dart';
import 'package:arcora/app/router.dart';
import 'package:arcora/core/constants/app_constants.dart';
import 'package:arcora/core/widgets/app_choice_chip.dart';
import 'package:arcora/core/widgets/skeleton.dart';
import 'package:arcora/core/models/enums.dart';
import 'package:arcora/core/theme/app_colors.dart';
import 'package:arcora/core/utils/formatters.dart';
import 'package:arcora/core/widgets/app_button.dart';
import 'package:arcora/core/widgets/app_dialogs.dart';
import 'package:arcora/core/widgets/async_body.dart';
import 'package:arcora/core/widgets/mascot_image.dart';
import 'package:arcora/core/widgets/status_chip.dart';
import 'package:arcora/features/orders/data/order.dart';
import 'package:arcora/features/orders/data/whatsapp_service.dart';
import 'package:arcora/features/orders/providers/order_providers.dart';
import 'package:arcora/features/transactions/presentation/transaction_form_screen.dart';

/// Detail pesanan bergaya invoice (desain "Invoice Detail").
///
/// [DIUBAH] Desain punya tabel item (Qty/Harga), diskon, dan jatuh tempo, tetapi
/// database hanya menyimpan satu nilai pesanan; maka rincian ditampilkan sebagai
/// satu baris pekerjaan.
/// [DIUBAH] Tombol "Download Invoice" (PDF) diganti "Kirim via WhatsApp" karena
/// PRD menyatakan laporan PDF belum disetujui, sedangkan WhatsApp adalah kebutuhan.
/// [DITAMBAH] Riwayat pembayaran, tombol Catat Pembayaran, dan ubah status pengerjaan.
class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({super.key, required this.id});

  final String id;

  /// Hapus pesanan setelah konfirmasi (hard delete sesuai keputusan PRD).
  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus pesanan?',
      message: 'Pesanan dihapus permanen. Transaksi pembayaran yang pernah dicatat tetap tersimpan di buku kas.',
    );
    if (!ok) return;
    try {
      await ref.read(orderRepositoryProvider).delete(id);
      if (!context.mounted) return;
      invalidateFinanceData(ref);
      showAppSnackBar(context, 'Pesanan dihapus');
      context.pop();
    } catch (error) {
      if (context.mounted) showErrorSnackBar(context, error);
    }
  }

  /// Membuka WhatsApp berisi pesan info pembayaran. Tidak ada status "terkirim"
  /// yang dicatat (aturan PRD): pengguna menekan kirim sendiri di WhatsApp.
  Future<void> _sendWhatsApp(BuildContext context, Order order) async {
    final opened = await WhatsAppService.openChat(
      phone: order.customerPhone,
      message: WhatsAppService.buildPaymentMessage(order),
    );
    if (!opened && context.mounted) {
      showAppSnackBar(context, 'Tidak dapat membuka WhatsApp di perangkat ini.', isError: true);
    }
  }

  /// Mengubah status pengerjaan dari chip.
  Future<void> _changeJobStatus(BuildContext context, WidgetRef ref, JobStatus status) async {
    try {
      await ref.read(orderRepositoryProvider).updateJobStatus(id, status);
      invalidateFinanceData(ref);
    } catch (error) {
      if (context.mounted) showErrorSnackBar(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderByIdProvider(id));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Invoice'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context, ref),
          ),
        ],
      ),
      body: AsyncBody(
        value: order,
        loading: const Padding(padding: EdgeInsets.all(16), child: SkeletonCard(height: 420)),
        onRetry: () => ref.invalidate(orderByIdProvider(id)),
        builder: (o) => Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _InvoiceCard(order: o),
                  const SizedBox(height: 16),
                  Text('Status Pengerjaan',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final s in JobStatus.values)
                        AppChoiceChip(label: s.label, selected: o.jobStatus == s, onSelected: () => _changeJobStatus(context, ref, s)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (!o.isPaidOff)
                    AppButton(
                      label: 'Catat Pembayaran',
                      icon: Icons.add_card_outlined,
                      onPressed: () => context.push(
                        AppRoutes.transactionForm,
                        extra: TransactionFormArgs(type: TransactionType.pemasukan, orderId: o.id),
                      ),
                    ),
                ],
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: AppButton(
                        label: 'Kirim via WhatsApp',
                        icon: Icons.chat_outlined,
                        onPressed: () => _sendWhatsApp(context, o),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: AppButton(
                        label: 'Ubah',
                        icon: Icons.edit_outlined,
                        style: AppButtonStyle.soft,
                        onPressed: () => context.push(AppRoutes.orderForm, extra: o),
                      ),
                    ),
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

/// Kartu putih bergaya invoice berisi data pelanggan, rincian, total, dan pembayaran.
class _InvoiceCard extends StatelessWidget {
  const _InvoiceCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppLogo(height: 34),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppConstants.appName.toUpperCase(), style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    Text(AppConstants.workshopName, style: textTheme.labelSmall),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('#${order.invoiceNumber}', style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  order.isPaidOff ? const StatusChip.paid() : const StatusChip.pending(),
                ],
              ),
            ],
          ),
          const Divider(height: 28),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _InfoBlock(label: 'Tanggal Pesanan', icon: Icons.calendar_today_outlined, value: Formatters.date(order.orderDate)),
              ),
              Expanded(
                child: _InfoBlock(
                  label: 'Pelanggan',
                  icon: Icons.person,
                  value: order.customerName,
                  extra: [
                    if (order.customerPhone.isNotEmpty) Formatters.displayPhone(order.customerPhone),
                    if ((order.customerAddress ?? '').isNotEmpty) order.customerAddress!,
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _sectionBar(context, 'Detail Pekerjaan'),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Expanded(child: Text(order.jobName, style: textTheme.bodyMedium)),
                Text(Formatters.rupiah(order.value), style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: context.palette.primarySoft, borderRadius: BorderRadius.circular(10)),
            child: Row(
              children: [
                Expanded(child: Text('Total', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700))),
                Text(Formatters.rupiah(order.value), style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _sectionBar(context, 'Informasi Pembayaran'),
          _payRow(context, 'DP awal', Formatters.rupiah(order.dpAmount)),
          _payRow(context, 'Total dibayar', Formatters.rupiah(order.totalPaid), AppColors.income),
          _payRow(context, 'Sisa tagihan', Formatters.rupiah(order.remaining),
              order.isPaidOff ? AppColors.income : AppColors.expense, true),
          if (order.payments.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('Riwayat Pembayaran', style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            for (final p in order.payments)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, size: 16, color: AppColors.income),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('${Formatters.date(p.date)} • ${p.method ?? '-'}', style: textTheme.bodySmall),
                    ),
                    Text(Formatters.rupiah(p.amount), style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: context.palette.primarySoft, borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                const Icon(Icons.sticky_note_2_outlined, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('Terima kasih telah menggunakan jasa kami!', style: textTheme.bodySmall),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Bilah judul abu-abu untuk tiap bagian invoice.
  Widget _sectionBar(BuildContext context, String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(color: context.palette.surfaceAlt, borderRadius: BorderRadius.circular(8)),
      child: Text(title, style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
    );
  }

  /// Satu baris label-nilai pada bagian pembayaran.
  Widget _payRow(BuildContext context, String label, String value, [Color? color, bool bold = false]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: color,
                  fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

/// Blok info kecil (label, ikon+nilai, baris tambahan).
class _InfoBlock extends StatelessWidget {
  const _InfoBlock({required this.label, required this.icon, required this.value, this.extra = const []});

  final String label;
  final IconData icon;
  final String value;
  final List<String> extra;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.labelSmall?.copyWith(color: context.palette.textSecondary)),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(icon, size: 14),
            const SizedBox(width: 6),
            Expanded(child: Text(value, style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600))),
          ],
        ),
        for (final line in extra)
          Padding(
            padding: const EdgeInsets.only(top: 2, left: 20),
            child: Text(line, style: textTheme.labelSmall),
          ),
      ],
    );
  }
}
