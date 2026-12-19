import 'package:arcora/core/constants/app_constants.dart';

/// Profil pengelola bengkel (baris di tabel `pengguna`).
/// `id` sama dengan ID Supabase Auth (`auth.uid()`).
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  final String id;
  final String name;
  final String email;

  /// Nilai mentah `pengguna.peran` ("owner" / "admin").
  final String role;

  /// Membuat [AppUser] dari satu baris hasil query Supabase.
  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
        id: map['id_pengguna'] as String,
        name: (map['nama'] as String?) ?? '',
        email: (map['email'] as String?) ?? '',
        role: (map['peran'] as String?) ?? '',
      );

  /// True bila pengguna adalah owner (hak akses penuh).
  bool get isOwner => role == AppConstants.roleOwner;

  /// Nama peran untuk ditampilkan di UI.
  String get roleLabel => isOwner ? 'Owner' : 'Admin';
}
