/// Build-time configuration. Pass values with `--dart-define`, e.g.
/// `flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000`.
abstract final class AppConfig {
  /// Origin of the Apna Dukaan backend (no trailing slash, no `/api/v1`).
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'https://apnadukaan.co.in');

  static const supportPhone = String.fromEnvironment('SUPPORT_PHONE');
}
