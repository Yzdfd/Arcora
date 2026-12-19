import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:arcora/core/theme/app_colors.dart';
import 'package:arcora/core/utils/validators.dart';
import 'package:arcora/core/widgets/app_button.dart';
import 'package:arcora/core/widgets/app_dialogs.dart';
import 'package:arcora/core/widgets/app_text_field.dart';
import 'package:arcora/features/auth/data/app_user.dart';
import 'package:arcora/features/users/providers/user_providers.dart';

/// Form owner membuat atau mengubah akun admin.
///
/// Mode ubah (saat [existing] diisi): password opsional - kosongkan bila tidak
/// ingin diganti. Peran selalu "admin" dan tidak bisa diubah dari sini.
class AdminFormScreen extends ConsumerStatefulWidget {
  const AdminFormScreen({super.key, this.existing});

  final AppUser? existing;

  @override
  ConsumerState<AdminFormScreen> createState() => _AdminFormScreenState();
}

class _AdminFormScreenState extends ConsumerState<AdminFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.existing?.name);
  late final _emailController = TextEditingController(text: widget.existing?.email);
  final _passwordController = TextEditingController();
  bool _isSaving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Validasi lalu panggil Edge Function (buat atau ubah).
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final repo = ref.read(userRepositoryProvider);
      if (_isEdit) {
        await repo.updateAdmin(
          id: widget.existing!.id,
          name: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
        );
      } else {
        await repo.createAdmin(
          name: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
        );
      }
      ref.invalidate(usersProvider);
      if (!mounted) return;
      showAppSnackBar(context, _isEdit ? 'Data admin diperbarui' : 'Akun admin berhasil dibuat');
      context.pop();
    } catch (error) {
      if (mounted) showErrorSnackBar(context, error);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah Admin' : 'Tambah Admin')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: p.primarySoft, borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  const Icon(Icons.admin_panel_settings_outlined, color: AppColors.primaryDeep),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Akun ini akan memiliki peran Admin (tidak bisa mengelola pengguna).',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            AppTextField(
              controller: _nameController,
              label: 'Nama Lengkap',
              hint: 'Nama admin',
              textInputAction: TextInputAction.next,
              validator: (v) => Validators.required(v, 'Nama'),
            ),
            const SizedBox(height: 18),
            AppTextField(
              controller: _emailController,
              label: 'Email',
              hint: 'email@contoh.com',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: Validators.email,
            ),
            const SizedBox(height: 18),
            AppTextField(
              controller: _passwordController,
              label: _isEdit ? 'Password Baru (opsional)' : 'Password Awal',
              hint: _isEdit ? 'Kosongkan jika tidak diganti' : 'Minimal 6 karakter',
              isPassword: true,
              validator: _isEdit
                  ? (v) => (v == null || v.isEmpty) ? null : Validators.password(v)
                  : Validators.password,
            ),
            const SizedBox(height: 28),
            AppButton(
              label: _isEdit ? 'Simpan Perubahan' : 'Buat Akun Admin',
              isLoading: _isSaving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
