import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Languages the app is translated into. English is the default; text lives in lib/l10n/app_<code>.arb.
enum AppLanguage {
  en('English', 'English'),
  hi('हिन्दी', 'Hindi');

  const AppLanguage(this.nativeName, this.englishName);

  /// Always shown in its own script, so anyone can find their language.
  final String nativeName;
  final String englishName;

  Locale get locale => Locale(name);

  static AppLanguage fromCode(String? code) =>
      AppLanguage.values.firstWhere((l) => l.name == code, orElse: () => AppLanguage.en);
}

/// Where the chosen language is kept between launches. Reads are synchronous so the first
/// frame is already in the right language.
abstract class LanguageStore {
  String? read();
  Future<void> write(String code);
}

class PrefsLanguageStore implements LanguageStore {
  PrefsLanguageStore(this._prefs);
  static const _key = 'app_language';
  final SharedPreferences _prefs;

  @override
  String? read() => _prefs.getString(_key);

  @override
  Future<void> write(String code) => _prefs.setString(_key, code);
}

/// For tests, and the fallback if device storage can't be opened.
class MemoryLanguageStore implements LanguageStore {
  MemoryLanguageStore([this._code]);
  String? _code;

  @override
  String? read() => _code;

  @override
  Future<void> write(String code) async => _code = code;
}

/// Overridden in main() with [PrefsLanguageStore] once SharedPreferences has loaded.
final languageStoreProvider = Provider<LanguageStore>((_) => MemoryLanguageStore());

/// The app's language. Changing it rebuilds the whole app in the new language right away.
class LanguageController extends Notifier<AppLanguage> {
  @override
  AppLanguage build() => AppLanguage.fromCode(ref.read(languageStoreProvider).read());

  Future<void> set(AppLanguage language) async {
    if (language == state) return;
    state = language;
    await ref.read(languageStoreProvider).write(language.name);
  }
}

final languageProvider = NotifierProvider<LanguageController, AppLanguage>(LanguageController.new);
