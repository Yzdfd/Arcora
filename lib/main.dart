import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:arcora/app/app.dart';
import 'package:arcora/core/config/env.dart';
import 'package:arcora/core/providers/theme_provider.dart';

/// Titik masuk aplikasi: menyiapkan format tanggal Indonesia, penyimpanan
/// lokal (tema), koneksi Supabase, lalu menjalankan aplikasi di dalam
/// [ProviderScope] (Riverpod).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  final prefs = await SharedPreferences.getInstance();
  await Supabase.initialize(
    url: Env.supabaseUrl,
    anonKey: Env.supabasePublishableKey,
  );
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const ArcoraApp(),
    ),
  );
}
