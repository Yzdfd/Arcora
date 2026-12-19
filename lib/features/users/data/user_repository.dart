import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:arcora/core/constants/app_constants.dart';
import 'package:arcora/features/auth/data/app_user.dart';

/// Pengelolaan akun pengguna.
///
/// Membuat/mengubah/menghapus akun login orang lain membutuhkan `service_role`
/// yang TIDAK boleh ada di aplikasi mobile (aturan keamanan PRD). Karena itu
/// semua operasinya dikerjakan Edge Function `manage-user` di server, yang
/// memeriksa hak akses pemanggil (owner / pengguna itu sendiri).
class UserRepository {
  UserRepository(this._client);

  final SupabaseClient _client;

  /// Semua pengelola bengkel (owner & admin), urut nama.
  Future<List<AppUser>> fetchAll() async {
    final rows = await _client.from(DbTables.users).select().order('nama');
    return rows.map(AppUser.fromMap).toList();
  }

  /// Memanggil Edge Function dengan [action] dan data tambahan.
  /// Error server (4xx/5xx) dilempar sebagai `FunctionException` dan diterjemahkan
  /// oleh `friendlyError`.
  Future<void> _invoke(String action, Map<String, dynamic> data) async {
    await _client.functions.invoke(
      AppConstants.manageUserFunction,
      body: {'action': action, ...data},
    );
  }

  /// Owner: membuat akun admin baru.
  Future<void> createAdmin({
    required String name,
    required String email,
    required String password,
  }) =>
      _invoke('create', {'nama': name.trim(), 'email': email.trim(), 'password': password});

  /// Owner: mengubah data admin. [password] null/kosong berarti tidak diganti.
  Future<void> updateAdmin({
    required String id,
    required String name,
    required String email,
    String? password,
  }) =>
      _invoke('update', {
        'id': id,
        'nama': name.trim(),
        'email': email.trim(),
        if (password != null && password.isNotEmpty) 'password': password,
      });

  /// Owner: menghapus akun admin. Ditolak bila admin itu sudah mencatat transaksi
  /// (relasi database), dengan pesan yang jelas dari server.
  Future<void> deleteAdmin(String id) => _invoke('delete', {'id': id});

  /// Pengguna mana pun: mengubah nama & email akunnya sendiri (peran tidak bisa diubah).
  Future<void> updateSelf({required String name, required String email}) =>
      _invoke('update-self', {'nama': name.trim(), 'email': email.trim()});
}
