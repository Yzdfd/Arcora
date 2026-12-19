import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:arcora/core/providers/supabase_providers.dart';
import 'package:arcora/features/auth/data/app_user.dart';
import 'package:arcora/features/users/data/user_repository.dart';

/// Repository pengguna.
final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepository(ref.watch(supabaseProvider)),
);

/// Daftar seluruh pengelola bengkel.
final usersProvider = FutureProvider.autoDispose<List<AppUser>>(
  (ref) => ref.watch(userRepositoryProvider).fetchAll(),
);
