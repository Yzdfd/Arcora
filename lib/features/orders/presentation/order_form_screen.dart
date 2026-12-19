import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:arcora/app/data_refresh.dart';
import 'package:arcora/app/router.dart';
import 'package:arcora/core/constants/app_constants.dart';
import 'package:arcora/core/models/enums.dart';
import 'package:arcora/core/theme/app_colors.dart';
import 'package:arcora/core/utils/formatters.dart';
import 'package:arcora/core/utils/rupiah_input_formatter.dart';
import 'package:arcora/core/utils/validators.dart';
import 'package:arcora/core/widgets/app_button.dart';
import 'package:arcora/core/widgets/app_choice_chip.dart';
import 'package:arcora/core/widgets/async_body.dart';
import 'package:arcora/core/widgets/skeleton.dart';
import 'package:arcora/core/widgets/app_dialogs.dart';
import 'package:arcora/core/widgets/app_text_field.dart';
import 'package:arcora/features/customers/data/customer.dart';
import 'package:arcora/features/customers/presentation/customer_form_sheet.dart';
import 'package:arcora/features/customers/providers/customer_providers.dart';
import 'package:arcora/features/orders/data/order.dart';
import 'package:arcora/features/orders/providers/order_providers.dart';

/// Form buat / ubah pesanan. Pesanan wajib terhubung ke satu pelanggan (aturan PRD).
///
/// [DITAMBAH] Kolom DP + metode DP saat membuat pesanan; DP otomatis dicatat
/// sebagai transaksi pemasukan. Saat mengubah, DP dikunci - pembayaran
/// berikutnya dicatat lewat "Catat Pembayaran".
class OrderFormScreen extends ConsumerStatefulWidget {
  const OrderFormScreen({super.key, this.existing});

  /// Pesanan yang diedit; `null` untuk pesanan baru.
  final Order? existing;

  @override
  ConsumerState<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends ConsumerState<OrderFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _jobController = TextEditingController(text: widget.existing?.jobName);
  late final _valueController = TextEditingController(
    text: widget.existing == null ? '' : RupiahInputFormatter.format(widget.existing!.value),
  );
  final _dpController = TextEditingController();
  late final _dateController = TextEditingController(text: Formatters.date(_date));
  late DateTime _date = widget.existing?.orderDate ?? DateTime.now();
  late JobStatus _jobStatus = widget.existing?.jobStatus ?? JobStatus.menunggu;
  String _dpMethod = AppConstants.paymentMethods.first;
  String? _customerId;
  String? _customerName;
  bool _isSaving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _customerId = widget.existing?.customerId;
    _customerName = widget.existing?.customerName;
    _dpController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _jobController.dispose();
    _valueController.dispose();
    _dpController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  /// Membuka pemilih tanggal pesanan.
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

  /// Bottom sheet pemilih pelanggan, dengan pintasan "Pelanggan baru".
  ///
  /// [DIPERBAIKI v1] Daftar pelanggan sebelumnya kosong karena dibaca dengan
  /// `ref.read` dari provider auto-dispose yang belum pernah dimuat. Kini sheet
  /// memantau provider-nya sendiri (`ref.watch` di dalam [Consumer]) sehingga data
  /// dimuat dengan skeleton lalu tampil, lengkap dengan kolom pencarian.
  Future<void> _pickCustomer() async {
    final picked = await showModalBottomSheet<Customer>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _CustomerPickerSheet(),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _customerId = picked.id;
      _customerName = picked.name;
    });
  }

  /// Validasi lalu simpan pesanan (baru / ubah).
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_customerId == null) {
      showAppSnackBar(context, 'Pilih pelanggan terlebih dahulu', isError: true);
      return;
    }

    setState(() => _isSaving = true);
    try {
      final draft = OrderDraft(
        customerId: _customerId!,
        jobName: _jobController.text,
        orderDate: _date,
        value: Formatters.digitsToInt(_valueController.text).toDouble(),
        jobStatus: _jobStatus,
        dpAmount: _isEdit ? 0 : Formatters.digitsToInt(_dpController.text).toDouble(),
        dpMethod: _dpMethod,
      );
      final repo = ref.read(orderRepositoryProvider);
      final saved = _isEdit ? await repo.update(widget.existing!.id, draft) : await repo.create(draft);
      invalidateFinanceData(ref);
      if (!mounted) return;
      showAppSnackBar(context, _isEdit ? 'Pesanan diperbarui' : 'Pesanan dibuat');
      if (_isEdit) {
        context.pop();
      } else {
        context.pushReplacement(AppRoutes.orderDetail(saved.id));
      }
    } catch (error) {
      if (mounted) showErrorSnackBar(context, error);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasDp = Formatters.digitsToInt(_dpController.text) > 0;
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah Pesanan' : 'Pesanan Baru')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: AppButton(
            label: _isEdit ? 'Simpan Perubahan' : 'Simpan Pesanan',
            icon: Icons.arrow_forward,
            isLoading: _isSaving,
            onPressed: _save,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Pelanggan', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _pickCustomer,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.palette.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: context.palette.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.person_outline),
                    const SizedBox(width: 12),
                    Expanded(child: Text(_customerName ?? 'Pilih pelanggan')),
                    const Icon(Icons.keyboard_arrow_down),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: _jobController,
              label: 'Nama / Deskripsi Pekerjaan',
              hint: 'Mis. Pengelasan pagar rumah',
              textInputAction: TextInputAction.next,
              validator: (v) => Validators.required(v, 'Nama pekerjaan'),
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: _valueController,
              label: 'Total Harga',
              hint: 'Rp 0',
              keyboardType: TextInputType.number,
              inputFormatters: [RupiahInputFormatter()],
              validator: Validators.amount,
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: _dateController,
              label: 'Tanggal Pesanan',
              readOnly: true,
              onTap: _pickDate,
              suffixIcon: const Icon(Icons.calendar_month_outlined),
            ),
            const SizedBox(height: 20),
            if (!_isEdit) ...[
              AppTextField(
                controller: _dpController,
                label: 'DP / Uang Muka (opsional)',
                hint: 'Rp 0',
                keyboardType: TextInputType.number,
                inputFormatters: [RupiahInputFormatter()],
                validator: (v) {
                  final dp = Formatters.digitsToInt(v ?? '');
                  final total = Formatters.digitsToInt(_valueController.text);
                  return dp > total ? 'Jumlah DP tidak boleh melebihi nilai pesanan!' : null;
                },
              ),
              if (hasDp) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final m in AppConstants.paymentMethods)
                      AppChoiceChip(label: m, selected: _dpMethod == m, onSelected: () => setState(() => _dpMethod = m)),
                  ],
                ),
              ],
              const SizedBox(height: 20),
            ],
            Text('Status Pengerjaan', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final s in JobStatus.values)
                  AppChoiceChip(label: s.label, selected: _jobStatus == s, onSelected: () => setState(() => _jobStatus = s)),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

/// Isi bottom sheet pemilih pelanggan: pencarian + daftar + "Pelanggan baru".
class _CustomerPickerSheet extends ConsumerStatefulWidget {
  const _CustomerPickerSheet();

  @override
  ConsumerState<_CustomerPickerSheet> createState() => _CustomerPickerSheetState();
}

class _CustomerPickerSheetState extends ConsumerState<_CustomerPickerSheet> {
  String _query = '';

  /// Membuat pelanggan baru lewat form lalu langsung memilihnya.
  Future<void> _createCustomer() async {
    final created = await showCustomerFormSheet(context);
    if (mounted && created != null) Navigator.pop(context, created);
  }

  @override
  Widget build(BuildContext context) {
    final customers = ref.watch(customersProvider);
    final height = MediaQuery.of(context).size.height * 0.7;
    return SizedBox(
      height: height,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 12 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          children: [
            Text('Pilih Pelanggan',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            TextField(
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: const InputDecoration(
                hintText: 'Cari pelanggan...',
                prefixIcon: Icon(Icons.search),
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.primary,
                child: Icon(Icons.person_add_alt_1_outlined, color: AppColors.onPrimary),
              ),
              title: const Text('Pelanggan baru', style: TextStyle(fontWeight: FontWeight.w700)),
              onTap: _createCustomer,
            ),
            Expanded(
              child: AsyncBody(
                value: customers,
                loading: const SkeletonList(itemCount: 4, padding: EdgeInsets.symmetric(vertical: 8)),
                onRetry: () => ref.invalidate(customersProvider),
                builder: (all) {
                  final list = all.where((c) => c.name.toLowerCase().contains(_query)).toList();
                  if (list.isEmpty) {
                    return const Center(child: Text('Belum ada pelanggan. Tambahkan lewat "Pelanggan baru".'));
                  }
                  return ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (context, i) => ListTile(
                      leading: CircleAvatar(
                        backgroundColor: context.palette.primarySoft,
                        child: Text(list[i].initial, style: const TextStyle(fontWeight: FontWeight.w800)),
                      ),
                      title: Text(list[i].name),
                      subtitle: Text(Formatters.displayPhone(list[i].phone)),
                      onTap: () => Navigator.pop(context, list[i]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
