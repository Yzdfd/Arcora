import 'package:flutter/material.dart';
import 'package:arcora/core/errors/app_exception.dart';
import 'package:arcora/core/theme/app_colors.dart';

/// Dialog konfirmasi (mis. sebelum hapus). Mengembalikan `true` bila disetujui.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Hapus',
  bool destructive = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: context.palette.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text('Batal', style: TextStyle(color: context.palette.textSecondary)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(
            foregroundColor: destructive ? AppColors.expense : AppColors.primaryDeep,
          ),
          child: Text(confirmLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Menampilkan snackbar singkat. Saat [isError] true warnanya merah.
void showAppSnackBar(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: isError ? AppColors.expense : AppColors.dark,
      ),
    );
}

/// Menampilkan [error] apa pun sebagai snackbar merah berisi pesan ramah.
void showErrorSnackBar(BuildContext context, Object error) =>
    showAppSnackBar(context, friendlyError(error), isError: true);
