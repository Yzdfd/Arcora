import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:arcora/core/constants/app_constants.dart';
import 'package:arcora/core/errors/app_exception.dart';
import 'package:arcora/features/auth/data/app_user.dart';


/// Hasil registrasi owner.
enum RegisterResult {
  /// Akun langsung aktif & sudah login.
  signedIn,

  /// Supabase meminta konfirmasi email sebelum login.
  needsEmailConfirmation,
}
/// Semua operasi autentikasi memakai Supabase Auth.
/// Password TIDAK pernah disimpan di tabel aplikasi (sesuai PRD).
class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  /// Mengambil profil pengguna yang sedang login dari tabel `pengguna`.
  ///
  /// Role SELALU dibaca dari database - bukan dari pilihan di layar login -
  /// sesuai aturan PRD agar admin tidak bisa menyamar sebagai owner.
  Future<AppUser?> fetchCurrentProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    final row = await _client
        .from(DbTables.users)
        .select()
        .eq('id_pengguna', user.id)
        .maybeSingle();
    return row == null ? null : AppUser.fromMap(row);
  }

  /// Login dengan email & password, lalu memastikan akun terdaftar sebagai
  /// pengelola. Bila tidak, sesi langsung ditutup dan error dilempar.
  Future<void> signIn({required String email, required String password}) async {
    await _client.auth.signInWithPassword(email: email.trim(), password: password);
    final profile = await fetchCurrentProfile();
    if (profile == null) {
      await _client.auth.signOut();
      throw const AppException(
        'Akun ini belum terdaftar sebagai pengelola bengkel. Hubungi owner.',
      );
    }
  }
  
  /// Registrasi owner. Baris `pengguna` dibuat oleh trigger database
  /// (lihat `supabase/schema_additions.sql`); hanya pendaftar pertama yang
  /// menjadi owner, karena cakupan awal adalah satu bengkel.
  Future<RegisterResult> registerOwner({
    required String name,
    required String email,
    required String password,
    String phone = '',
  }) async {
    final response = await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {
        'nama': name.trim(),
        if (phone.trim().isNotEmpty) 'nomor_hp': phone.trim(),
      },
    );

    if (response.session == null) return RegisterResult.needsEmailConfirmation;

    final profile = await fetchCurrentProfile();
    if (profile == null) {
      await _client.auth.signOut();
      throw const AppException(
        'Owner untuk bengkel ini sudah terdaftar. Minta owner membuatkan akun admin.',
      );
    }
    return RegisterResult.signedIn;
  }


  /// Mengganti password akun yang sedang login.
  Future<void> changePassword(String newPassword) async {
    await _client.auth.updateUser(UserAttributes(password: newPassword));
  }

  /// Keluar dari akun.
  Future<void> signOut() => _client.auth.signOut();
}
