import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/settings/language.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Load the saved language before the first frame, so the app never flashes English.
  LanguageStore languages;
  try {
    languages = PrefsLanguageStore(await SharedPreferences.getInstance());
  } catch (_) {
    languages = MemoryLanguageStore(); // storage unavailable → English, not saved
  }
  runApp(
    // No automatic retries: screens show their own "Try again" buttons.
    ProviderScope(
      retry: (_, _) => null,
      overrides: [languageStoreProvider.overrideWithValue(languages)],
      child: const ApnaDukaanApp(),
    ),
  );
}
