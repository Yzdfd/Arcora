import 'package:arcora/core/utils/formatters.dart';

/// Validator form yang dipakai ulang di semua layar.
/// Setiap fungsi mengembalikan pesan error, atau `null` bila valid.
abstract final class Validators {
  /// Wajib diisi.
  static String? required(String? value, [String field = 'Kolom ini']) {
    if (value == null || value.trim().isEmpty) return '$field wajib diisi';
    return null;
  }

  /// Email wajib berformat valid (DB hanya mengecek tanda @, di sini lebih ketat).
  static String? email(String? value) {
    final empty = required(value, 'Email');
    if (empty != null) return empty;
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value!.trim());
    return ok ? null : 'Format email tidak valid';
  }

  /// Nomor WhatsApp harus lolos constraint DB `^62[0-9]{8,13}$` setelah dinormalisasi.
  static String? whatsapp(String? value) {
    final empty = required(value, 'Nomor WhatsApp');
    if (empty != null) return empty;
    final ok = RegExp(r'^62[0-9]{8,13}$').hasMatch(Formatters.normalizePhone(value!));
    return ok ? null : 'Gunakan format 08xxxxxxxxxx atau 62xxxxxxxxxx';
  }

  /// Nomor telepon opsional: boleh kosong, tapi bila diisi harus valid.
  static String? optionalPhone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return whatsapp(value);
  }

  /// Password minimal 6 karakter (batas bawaan Supabase Auth).
  static String? password(String? value) {
    final empty = required(value, 'Password');
    if (empty != null) return empty;
    return value!.length >= 6 ? null : 'Password minimal 6 karakter';
  }

  /// Konfirmasi password harus sama dengan password asli.
  static String? confirmPassword(String? value, String original) {
    final empty = required(value, 'Konfirmasi password');
    if (empty != null) return empty;
    return value == original ? null : 'Konfirmasi password tidak sama';
  }

  /// Nominal uang harus lebih dari nol.
  static String? amount(String? value) {
    return Formatters.digitsToInt(value ?? '') > 0
        ? null
        : 'Nominal harus lebih dari 0';
  }
}
