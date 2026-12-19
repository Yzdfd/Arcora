import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:arcora/core/providers/supabase_providers.dart';
import 'package:arcora/features/auth/data/app_user.dart';
import 'package:arcora/features/auth/data/auth_repository.dart';

/// Repository autentikasi.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(supabaseProvider)),
);

/// Profil pengguna yang sedang login (role terverifikasi dari database).
/// Otomatis dimuat ulang ketika status login berubah.
final currentProfileProvider = FutureProvider<AppUser?>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(authRepositoryProvider).fetchCurrentProfile();
});
