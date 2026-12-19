import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Instance [SharedPreferences]. Nilainya di-override di `main()` setelah dimuat,
/// sehingga tema tersimpan sudah siap sebelum layar pertama tampil (tanpa kedip).
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override sharedPreferencesProvider di main().'),
);

/// Mode tema pilihan pengguna (terang / gelap) yang disimpan permanen.
/// [DITAMBAH v1] Menu Profil > Tampilan.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const String _key = 'theme_mode';

  /// Membaca pilihan tersimpan; bawaan mode terang.
  @override
  ThemeMode build() {
    final saved = ref.watch(sharedPreferencesProvider).getString(_key);
    return saved == 'dark' ? ThemeMode.dark : ThemeMode.light;
  }

  /// Mengganti mode tema dan menyimpannya.
  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    await ref.read(sharedPreferencesProvider).setString(_key, mode == ThemeMode.dark ? 'dark' : 'light');
  }
}

/// Provider mode tema.
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);
