import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:arcora/core/utils/validators.dart';
import 'package:arcora/core/widgets/app_dialogs.dart';
import 'package:arcora/core/widgets/app_text_field.dart';
import 'package:arcora/features/auth/providers/auth_providers.dart';

/// Dialog ganti password (menu Profil > Keamanan) memakai Supabase Auth.
class ChangePasswordDialog extends ConsumerStatefulWidget {
  const ChangePasswordDialog({super.key});

  @override
  ConsumerState<ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends ConsumerState<ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  /// Validasi dan kirim password baru.
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      await ref.read(authRepositoryProvider).changePassword(_passwordController.text);
      if (!mounted) return;
      Navigator.pop(context);
      showAppSnackBar(context, 'Password berhasil diubah');
    } catch (error) {
      if (mounted) showErrorSnackBar(context, error);
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      title: const Text('Ubah Password'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              controller: _passwordController,
              hint: 'Password baru',
              isPassword: true,
              validator: Validators.password,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _confirmController,
              hint: 'Konfirmasi password',
              isPassword: true,
              validator: (v) => Validators.confirmPassword(v, _passwordController.text),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _isSaving ? null : () => Navigator.pop(context), child: const Text('Batal')),
        TextButton(
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Simpan'),
        ),
      ],
    );
  }
}
