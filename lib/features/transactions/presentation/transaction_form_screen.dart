import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:arcora/app/data_refresh.dart';
import 'package:arcora/app/router.dart';
import 'package:arcora/core/constants/app_constants.dart';
import 'package:arcora/core/errors/app_exception.dart';
import 'package:arcora/core/models/enums.dart';
import 'package:arcora/core/theme/app_colors.dart';
import 'package:arcora/core/utils/category_icons.dart';
import 'package:arcora/core/utils/formatters.dart';
import 'package:arcora/core/utils/rupiah_input_formatter.dart';
import 'package:arcora/core/utils/validators.dart';
import 'package:arcora/core/widgets/app_button.dart';
import 'package:arcora/core/widgets/app_card.dart';
import 'package:arcora/core/widgets/app_choice_chip.dart';
import 'package:arcora/core/widgets/app_dialogs.dart';
import 'package:arcora/core/widgets/app_text_field.dart';
import 'package:arcora/core/widgets/skeleton.dart';
import 'package:arcora/features/categories/data/transaction_category.dart';
import 'package:arcora/features/categories/providers/category_providers.dart';
import 'package:arcora/features/orders/data/order.dart';
import 'package:arcora/features/orders/providers/order_providers.dart';
import 'package:arcora/features/transactions/data/cash_transaction.dart';
import 'package:arcora/features/transactions/providers/transaction_providers.dart';

/// Parameter untuk membuka form transaksi.
class TransactionFormArgs {
  const TransactionFormArgs({this.type = TransactionType.pemasukan, this.existing, this.orderId});

  /// Jenis awal. Saat mengedit, jenis terkunci mengikuti transaksi yang diedit.
  final TransactionType type;

  /// Transaksi yang diedit; `null` berarti transaksi baru.
  final CashTransaction? existing;

  /// Pesanan yang langsung dipilih (dari tombol "Catat Pembayaran" di detail pesanan).
  final String? orderId;
}

/// Form tambah / ubah transaksi.
///
/// [DIUBAH v1] Layar pemilih jenis dihapus. Pemasukan/Pengeluaran kini dipilih
/// lewat toggle di layar yang sama, dan tombol "Simpan & Tambah Lagi" mengosongkan
/// form tanpa keluar, sehingga banyak transaksi bisa dicatat beruntun tanpa bolak-balik.
/// Transaksi yang baru disimpan pada sesi ini tampil di daftar di atas form.
/// [DITAMBAH] Pemasukan dapat dihubungkan ke "Pesanan terkait" (pembayaran bertahap).
class TransactionFormScreen extends ConsumerStatefulWidget {
  const TransactionFormScreen({super.key, required this.args});

  final TransactionFormArgs args;

  @override
  ConsumerState<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  late final TextEditingController _descriptionController;
  late final TextEditingController _amountController;
  late final TextEditingController _dateController;
  late TransactionType _type;
  late DateTime _date;
  late String _method;
  String? _categoryId;
  String? _orderId;
  bool _isSaving = false;

  /// Transaksi yang sudah disimpan pada sesi form ini (untuk mode "tambah lagi").
  final List<CashTransaction> _sessionSaved = [];

  CashTransaction? get _existing => widget.args.existing;
  bool get _isEdit => _existing != null;

  /// Toggle jenis disembunyikan saat edit atau saat membayar pesanan tertentu.
  bool get _showTypeToggle => !_isEdit && widget.args.orderId == null;

  @override
  void initState() {
    super.initState();
    final existing = _existing;
    _type = existing?.type ?? widget.args.type;
    _date = existing?.date ?? DateTime.now();
    _method = existing?.paymentMethod ?? AppConstants.paymentMethods.first;
    _categoryId = existing?.categoryId;
    _orderId = existing?.orderId ?? widget.args.orderId;
    _descriptionController = TextEditingController(text: existing?.description);
    _amountController = TextEditingController(
      text: existing == null ? '' : RupiahInputFormatter.format(existing.amount),
    );
    _dateController = TextEditingController(text: Formatters.date(_date));
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _descriptionController.dispose();
    _amountController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  /// Berpindah jenis. Kategori & pesanan dikosongkan karena daftarnya berbeda.
  void _changeType(TransactionType type) {
    if (type == _type) return;
    setState(() {
      _type = type;
      _categoryId = null;
      _orderId = null;
    });
  }

  /// Membuka pemilih tanggal dan menampilkan hasilnya di field.
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      locale: const Locale('id', 'ID'),
    );
    if (picked == null) return;
    setState(() {
      _date = picked;
      _dateController.text = Formatters.date(picked);
    });
  }

  /// Sisa tagihan yang masih boleh dibayar untuk [order]. Saat mengedit,
  /// nominal transaksi ini sendiri ikut dikembalikan agar tidak dihitung dua kali.
  double _availableRemaining(Order order) {
    final own = (_existing?.orderId == order.id) ? _existing!.amount : 0;
    return order.remaining + own;
  }

  /// Memilih pesanan yang dibayar. Nominal & keterangan diisi otomatis bila masih kosong.
  Future<void> _pickOrder(List<Order> orders) async {
    final candidates = orders.where((o) => !o.isPaidOff || o.id == _orderId).toList();
    final choice = await showModalBottomSheet<_OrderChoice>(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Center(
              child: Text('Pilih Pesanan',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.block),
              title: const Text('Tanpa pesanan (pemasukan umum)'),
              onTap: () => Navigator.pop(context, const _OrderChoice(null)),
            ),
            for (final o in candidates)
              ListTile(
                leading: const Icon(Icons.receipt_long_outlined, color: AppColors.primaryDeep),
                title: Text('${o.invoiceNumber} • ${o.jobName}'),
                subtitle: Text('${o.customerName} • Sisa ${Formatters.rupiah(_availableRemaining(o))}'),
                onTap: () => Navigator.pop(context, _OrderChoice(o)),
              ),
            if (candidates.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('Semua pesanan sudah lunas.', textAlign: TextAlign.center),
              ),
          ],
        ),
      ),
    );

    // `choice == null` berarti sheet ditutup tanpa memilih: pilihan lama dipertahankan.
    if (choice == null || !mounted) return;
    final picked = choice.order;
    setState(() {
      _orderId = picked?.id;
      if (picked != null) {
        if (_amountController.text.isEmpty) {
          _amountController.text = RupiahInputFormatter.format(_availableRemaining(picked));
        }
        if (_descriptionController.text.isEmpty) {
          _descriptionController.text = 'Pembayaran ${picked.jobName}';
        }
      }
    });
  }

  /// Mengosongkan isian untuk transaksi berikutnya. Tanggal & metode dipertahankan
  /// karena biasanya sama saat mencatat beberapa transaksi sekaligus.
  void _resetForNext() {
    setState(() {
      _descriptionController.clear();
      _amountController.clear();
      _categoryId = null;
      _orderId = null;
    });
    if (_scrollController.hasClients) {
      _scrollController.animateTo(0, duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
    }
  }

  /// Validasi lalu simpan.
  /// - [addAnother] true: form dikosongkan dan tetap di layar ini.
  /// - false: transaksi baru -> layar sukses; edit -> kembali ke detail.
  Future<void> _save({bool addAnother = false}) async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoryId == null) {
      showAppSnackBar(context, 'Pilih kategori terlebih dahulu', isError: true);
      return;
    }

    setState(() => _isSaving = true);
    try {
      final draft = TransactionDraft(
        type: _type,
        categoryId: _categoryId!,
        amount: Formatters.digitsToInt(_amountController.text).toDouble(),
        date: _date,
        paymentMethod: _method,
        description: _descriptionController.text,
        orderId: _type.isIncome ? _orderId : null,
      );
      final repo = ref.read(transactionRepositoryProvider);

      if (_isEdit) {
        await repo.update(_existing!.id, draft, previousOrderId: _existing!.orderId);
        invalidateFinanceData(ref);
        if (!mounted) return;
        showAppSnackBar(context, 'Transaksi diperbarui');
        context.pop();
        return;
      }

      final saved = await repo.create(draft);
      invalidateFinanceData(ref);
      if (!mounted) return;
      if (addAnother) {
        setState(() => _sessionSaved.insert(0, saved));
        _resetForNext();
        showAppSnackBar(context, '${_type.label} tersimpan. Silakan tambah lagi.');
      } else {
        context.pushReplacement(AppRoutes.transactionSuccess, extra: saved);
      }
    } catch (error) {
      if (mounted) showErrorSnackBar(context, error);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final orders = ref.watch(ordersProvider).valueOrNull ?? const <Order>[];
    final selectedOrder = orders.where((o) => o.id == _orderId).firstOrNull;
    final methods = {
      ...AppConstants.paymentMethods,
      if (_existing?.paymentMethod != null) _existing!.paymentMethod!,
    }.toList();

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah ${_type.label}' : 'Tambah Transaksi')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: _isEdit
              ? AppButton(label: 'Simpan Perubahan', isLoading: _isSaving, onPressed: _save)
              : Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Simpan & Tambah Lagi',
                        icon: Icons.add_rounded,
                        style: AppButtonStyle.soft,
                        onPressed: _isSaving ? null : () => _save(addAnother: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButton(
                        label: 'Simpan',
                        icon: Icons.check_rounded,
                        isLoading: _isSaving,
                        onPressed: () => _save(),
                      ),
                    ),
                  ],
                ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            if (_showTypeToggle) ...[
              _TypeToggle(type: _type, onChanged: _changeType),
              const SizedBox(height: 20),
            ],
            if (_sessionSaved.isNotEmpty) ...[
              _SessionList(items: _sessionSaved),
              const SizedBox(height: 20),
            ],
            const _SectionLabel('Kategori'),
            categories.when(
              loading: () => const SizedBox(height: 88, child: SkeletonCard(height: 88)),
              error: (e, _) => Text(friendlyError(e)),
              data: (all) => _buildCategoryGrid(all.where((c) => c.type == _type).toList()),
            ),
            const SizedBox(height: 20),
            if (_type.isIncome) ...[
              const _SectionLabel('Pesanan Terkait (opsional)'),
              _OrderSelector(
                order: selectedOrder,
                remaining: selectedOrder == null ? null : _availableRemaining(selectedOrder),
                onTap: () => _pickOrder(orders),
              ),
              const SizedBox(height: 20),
            ],
            AppTextField(
              controller: _descriptionController,
              label: 'Keterangan',
              hint: _type.isIncome ? 'Mis. Service las pagar' : 'Mis. Beli besi hollow',
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: _amountController,
              label: 'Nominal',
              hint: 'Rp 0',
              keyboardType: TextInputType.number,
              inputFormatters: [RupiahInputFormatter()],
              validator: Validators.amount,
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: _dateController,
              label: 'Tanggal',
              readOnly: true,
              onTap: _pickDate,
              suffixIcon: const Icon(Icons.calendar_month_outlined),
              validator: (v) => Validators.required(v, 'Tanggal'),
            ),
            const SizedBox(height: 20),
            const _SectionLabel('Metode Pembayaran'),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final m in methods)
                  AppChoiceChip(
                    label: m,
                    icon: m == 'Tunai' ? Icons.payments_outlined : null,
                    selected: _method == m,
                    onSelected: () => setState(() => _method = m),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Grid kategori berbentuk kotak; kuning saat dipilih.
  Widget _buildCategoryGrid(List<TransactionCategory> list) {
    if (list.isEmpty) {
      return Row(
        children: [
          const Expanded(child: Text('Belum ada kategori untuk jenis ini.')),
          TextButton(
            onPressed: () => context.push(AppRoutes.categories),
            child: const Text('Kelola kategori'),
          ),
        ],
      );
    }
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final c in list)
          _CategoryTile(
            category: c,
            selected: c.id == _categoryId,
            onTap: () => setState(() => _categoryId = c.id),
          ),
      ],
    );
  }
}

/// Pembungkus hasil pemilih pesanan agar "tanpa pesanan" (order null)
/// dapat dibedakan dari sheet yang hanya ditutup (hasil null).
class _OrderChoice {
  const _OrderChoice(this.order);

  final Order? order;
}

/// Toggle dua pilihan Pemasukan / Pengeluaran dengan pil yang bergeser halus.
class _TypeToggle extends StatelessWidget {
  const _TypeToggle({required this.type, required this.onChanged});

  final TransactionType type;
  final ValueChanged<TransactionType> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isIncome = type.isIncome;
    return Container(
      height: 54,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(color: p.surfaceAlt, borderRadius: BorderRadius.circular(18)),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            alignment: isIncome ? Alignment.centerLeft : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              child: Container(
                decoration: BoxDecoration(
                  color: isIncome ? AppColors.income : AppColors.expense,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(color: p.shadow, blurRadius: 8, offset: const Offset(0, 3))],
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final t in TransactionType.values)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(t),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            t.isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                            size: 18,
                            color: t == type ? Colors.white : p.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            t.label,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: t == type ? Colors.white : p.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Daftar ringkas transaksi yang sudah disimpan pada sesi ini + totalnya.
class _SessionList extends StatelessWidget {
  const _SessionList({required this.items});

  final List<CashTransaction> items;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      color: p.primarySoft,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle, size: 18, color: AppColors.income),
              const SizedBox(width: 8),
              Text('Baru disimpan (${items.length})',
                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 8),
          for (final t in items.take(4))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Icon(
                    t.type.isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                    size: 16,
                    color: t.type.isIncome ? AppColors.income : AppColors.expense,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: textTheme.bodySmall)),
                  Text(
                    Formatters.rupiah(t.amount),
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: t.type.isIncome ? AppColors.income : AppColors.expense,
                    ),
                  ),
                ],
              ),
            ),
          if (items.length > 4)
            Text('+ ${items.length - 4} lainnya', style: textTheme.labelSmall?.copyWith(color: p.textSecondary)),
        ],
      ),
    );
  }
}

/// Label judul bagian form.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
    );
  }
}

/// Kotak kategori (ikon + nama).
class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.selected, required this.onTap});

  final TransactionCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = selected ? AppColors.onPrimary : p.textPrimary;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 80,
        height: 80,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : p.surfaceAlt,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? AppColors.primaryDeep : Colors.transparent, width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(CategoryIcons.forName(category.name), size: 26, color: fg),
            const SizedBox(height: 4),
            Text(
              category.name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, height: 1.15, color: fg),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kotak pemilih pesanan terkait beserta info sisa tagihan.
class _OrderSelector extends StatelessWidget {
  const _OrderSelector({required this.order, required this.remaining, required this.onTap});

  final Order? order;
  final double? remaining;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: order == null ? p.surface : p.primarySoft,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: order == null ? p.border : AppColors.primary),
        ),
        child: Row(
          children: [
            const Icon(Icons.receipt_long_outlined, color: AppColors.primaryDeep),
            const SizedBox(width: 12),
            Expanded(
              child: order == null
                  ? const Text('Tanpa pesanan (pemasukan umum)')
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${order!.invoiceNumber} • ${order!.jobName}',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text('${order!.customerName} • Sisa tagihan ${Formatters.rupiah(remaining ?? 0)}',
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
            ),
            Icon(Icons.keyboard_arrow_down, color: p.textSecondary),
          ],
        ),
      ),
    );
  }
}
