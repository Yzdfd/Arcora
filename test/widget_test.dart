import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../lib/app/app.dart';
import '../lib/core/config/env.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: Env.supabaseUrl,
      anonKey: Env.supabasePublishableKey,
    );
  });

  testWidgets('Arcora app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: ArcoraApp()));

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
