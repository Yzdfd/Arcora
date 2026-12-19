import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:arcora/core/utils/formatters.dart';
import 'package:arcora/core/utils/validators.dart';
import 'package:arcora/core/widgets/app_button.dart';
import 'package:arcora/core/widgets/app_dialogs.dart';
import 'package:arcora/core/widgets/app_text_field.dart';
import 'package:arcora/features/customers/data/customer.dart';
import 'package:arcora/features/customers/providers/customer_providers.dart';

/// Membuka bottom sheet tambah / ubah pelanggan.
/// Mengembalikan [Customer] hasil simpan, atau `null` bila dibatalkan.
/// Dipakai ulang oleh layar Pelanggan dan form Pesanan ("pelanggan baru").
Future<Customer?> showCustomerFormSheet(BuildContext context, {Customer? existing}) {
  return showModalBottomSheet<Customer>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _CustomerFormSheet(existing: existing),
  );
}

class _CustomerFormSheet extends ConsumerStatefulWidget {
  const _CustomerFormSheet({this.existing});

  final Customer? existing;

  @override
  ConsumerState<_CustomerFormSheet> createState() => _CustomerFormSheetState();
}

class _CustomerFormSheetState extends ConsumerState<_CustomerFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.existing?.name);
  late final _phoneController = TextEditingController(text: widget.existing?.phone);
  late final _addressController = TextEditingController(text: widget.existing?.address);
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  /// Validasi lalu simpan (insert atau update) dan tutup sheet dengan hasilnya.
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final draft = CustomerDraft(
        name: _nameController.text,
        phone: Formatters.normalizePhone(_phoneController.text),
        address: _addressController.text,
      );
      final repo = ref.read(customerRepositoryProvider);
      final saved = widget.existing == null
          ? await repo.create(draft)
          : await repo.update(widget.existing!.id, draft);
      ref.invalidate(customersProvider);
      if (mounted) Navigator.pop(context, saved);
    } catch (error) {
      if (mounted) showErrorSnackBar(context, error);
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEdit ? 'Ubah Pelanggan' : 'Pelanggan Baru',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 18),
              AppTextField(
                controller: _nameController,
                label: 'Nama',
                hint: 'Nama pelanggan',
                prefixIcon: Icons.person_outline,
                validator: (v) => Validators.required(v, 'Nama'),
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _phoneController,
                label: 'Nomor WhatsApp',
                hint: '08xxxxxxxxxx',
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.chat_outlined,
                validator: Validators.whatsapp,
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _addressController,
                label: 'Alamat (opsional)',
                hint: 'Alamat pelanggan',
                maxLines: 2,
                prefixIcon: Icons.location_on_outlined,
              ),
              const SizedBox(height: 20),
              AppButton(label: 'Simpan', isLoading: _isSaving, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
