import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Error bisnis yang pesannya sudah siap ditampilkan ke pengguna.
class AppException implements Exception {
  const AppException(this.message);

  /// Pesan ramah pengguna (Bahasa Indonesia).
  final String message;

  @override
  String toString() => message;
}

/// Mengubah error apa pun (Supabase, jaringan, dll.) menjadi pesan yang
/// mudah dipahami. PRD mewajibkan umpan balik saat penyimpanan/autentikasi gagal.
String friendlyError(Object error) {
  if (error is AppException) return error.message;

  if (error is AuthException) {
    final msg = error.message.toLowerCase();
    if (msg.contains('invalid login')) return 'Email atau password salah.';
    if (msg.contains('already registered')) return 'Email sudah terdaftar.';
    if (msg.contains('password should be')) return 'Password minimal 6 karakter.';
    if (msg.contains('email not confirmed')) {
      return 'Email belum dikonfirmasi. Cek kotak masuk email Anda.';
    }
    if (msg.contains('rate limit')) {
      return 'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.';
    }
    return error.message;
  }

  if (error is PostgrestException) {
    switch (error.code) {
      case '23503': // foreign key violation
        return 'Data ini masih dipakai data lain sehingga tidak bisa dihapus.';
      case '23505': // unique violation
        return 'Data yang sama sudah ada.';
      case '23514': // check constraint
        return 'Format data tidak valid (cek nomor WhatsApp / email).';
      case '42501': // RLS menolak
        return 'Anda tidak memiliki izin untuk tindakan ini.';
      case 'P0001': // RAISE EXCEPTION dari trigger (mis. validasi DP)
        return error.message;
      default:
        return 'Gagal memproses data: ${error.message}';
    }
  }

  if (error is FunctionException) {
    final details = error.details;
    if (details is Map && details['error'] is String) {
      return details['error'] as String;
    }
    return 'Fungsi server gagal dijalankan (${error.status}).';
  }

  if (error is SocketException) {
    return 'Tidak ada koneksi internet. Periksa jaringan Anda.';
  }

  return 'Terjadi kesalahan tak terduga. Silakan coba lagi.';
}
