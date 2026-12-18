# AGENTS.md — Apna Dukaan owner app (Flutter)

Read this first. **After every change, update [docs/HISTORY.md](docs/HISTORY.md)** (newest entry first),
and [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) if the structure, routes or packages changed.

## What it is

The mobile app for **shop owners**. They sign in with a username and password created by an admin, see their shops,
switch between them, edit details, photos and location, and add new shops (hidden until an admin approves them).
The full design is in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

- **Backend:** the Next.js repo at `~/Documents/engineering/apna-dukaan` (GitHub `shubham-singh-ind/apna-dukaan`).
  The API contract is in that repo's **`docs/API.md`** under "Owner app". Read that, not the server code.
- **Platforms:** Android and iOS, plus web (Chrome) for development, because this Mac has no Android SDK and no full Xcode yet.
- **IDs:** Dart package `apna_dukaan_app`, app ID `store.apnadukaan.app`, display name "Apna Dukaan".

## Status

Steps 2–4 of ARCHITECTURE §3 are done. The app has:
- sign-in, my shops, switching shops, shop home, edit details
- **photos:** add, resize on the device, drag to reorder, make cover, delete
- **map location picker:** OpenStreetMap, "use my location"
- **add-shop flow:** Details → Photos → Location → "Sent for review"
- **open / closed today** (OpenNowCard on the shop home) and **weekly opening hours** (`/shop/:id/hours`)
- **language:** English (default) or Hindi, chosen on the login screen or in Account, saved on the device

**Next is step 5 (polish).** Release signing for the Play Store is also still to do.

## Where things are

```
assets/icon/                         app icon sources; tool/icon_layers.py builds them, `dart run flutter_launcher_icons`
                                     generates Android/iOS/web sizes (config at the end of pubspec.yaml)
lib/main.dart                        loads the saved language (SharedPreferences) → ProviderScope (retry disabled) → app
lib/app/app.dart, router.dart        MaterialApp.router; all auth redirects live in router.dart `redirect`
lib/app/theme/                       AppColors (brand indigo #4F46E5), AppTheme (Plus Jakarta Sans, M3)
lib/core/config.dart                 API_BASE_URL (--dart-define), default https://apnadukaan.co.in
lib/core/network/                    ApiClient (dio; unwraps {data}; 401 → session.handleUnauthorized), ApiException
lib/core/storage/token_storage.dart  SecureTokenStorage (flutter_secure_storage) / MemoryTokenStorage (tests)
lib/core/providers.dart              tokenStorageProvider, apiClientProvider
lib/core/settings/language.dart      AppLanguage (en, hi), LanguageStore (prefs / memory), languageProvider
lib/l10n/                            app_en.arb (template) + app_hi.arb → generated app_localizations*.dart;
                                     l10n.dart: context.l10n + AppText (times, days, open status, errors)
lib/features/settings/presentation/  language_sheet.dart (showLanguageSheet: login screen + Account)
lib/features/auth/                   AuthRepository, SessionController (sessionProvider: SignedIn/SignedOut), splash, login
lib/features/shops/                  Shop/ShopInput models, ShopsRepository, MyShopsController (myShopsProvider,
                                     shopByIdProvider, catalogProvider; photo + location ops), screens:
                                     list, home, form (edit + add step 1), photos (imagePickerProvider),
                                     location_picker (mapTileUrlProvider), opening_hours, submitted, switcher,
                                     widgets/ (open_now_card). Shop has weeklyHours (WeeklyHours), openNow, openStatus
lib/core/images/photo_compressor.dart PhotoCompressor (1280 px, JPEG 75, no EXIF) + photoCompressorProvider, formatBytes
lib/core/location/                   LocationService (geolocator; permission + friendly LocationFailure)
lib/features/account/                account + change password
lib/shared/widgets/                  AppLogo (brand badge, assets/brand/; not the launcher icon), StatusChip, ErrorView/EmptyState/MessageBanner, Skeleton, ShopImage,
                                     CategoryIcon (uploaded category PNG from `iconUrl`, else a generic icon)
test/                                widget flow tests: support/harness.dart (pumpApp with fake repos, image picker,
                                     location, language store; map tiles off) + support/fakes.dart; unit tests
```

## Commands

```
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000   # backend: `npm run dev` in the web repo
# against production instead: add APP_ALLOWED_ORIGINS="http://localhost:5050" to the server .env, restart, then
flutter run -d chrome --web-port 5050                                       # default API_BASE_URL is production
flutter analyze
flutter test
flutter build apk --release                 # → build/app/outputs/flutter-apk/app-release.apk (debug-signed for now)
flutter build apk --release --split-per-abi # smaller per-CPU APKs; phones use app-arm64-v8a-release.apk
```

**App icon:** after `dart run flutter_launcher_icons`, run `git checkout ios/Runner.xcodeproj/project.pbxproj`: the
tool wrongly changes `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS`. It also insets the Android adaptive
foreground by 16%, so the foreground is the full-size artwork (don't shrink it yourself).

Android: `INTERNET` permission must stay in `android/app/src/main/AndroidManifest.xml`. Only debug builds get it
automatically, so release APKs can't reach the API without it.

## Conventions

- **Import `package:material_ui/material_ui.dart`, never `package:flutter/material.dart`.** In Flutter 3.50, Material
  is a separate package, and the old import is a deprecated, separate copy, so mixing the two breaks `Theme`.
- **Riverpod 3:** providers retry failed builds automatically unless disabled. `main.dart` and the tests pass
  `retry: (_, _) => null`, because screens have their own "Try again" buttons.
- Formatting uses a line width of 120 (`analysis_options.yaml` → `formatter.page_width`).

- Code is organised by feature (`lib/features/<feature>/{data,domain,application,presentation}`).
  Screens → Riverpod controllers → repositories → `ApiClient` (dio). Screens never call dio directly.
- Models are written by hand with `fromJson`/`toJson`. The only generated code is the translations (gen-l10n).
- **No hard-coded user-facing text.** Add a key to **both** `lib/l10n/app_en.arb` and `app_hi.arb` (same keys;
  placeholders described in the English file), run `flutter pub get` (or `flutter gen-l10n`), then use
  `context.l10n.key`. Generated `app_localizations*.dart` are committed and excluded from analysis.
- **Data → text goes through `AppText`** in `lib/l10n/l10n.dart`: `l.time('21:00')` ("9:00 PM" / "रात 9:00"),
  `l.dayName(i)`, `l.daySlots(slots)`, `l.statusLine(openStatus)`, `l.hoursProblem(p)`, `l.apiError(e)`,
  `l.locationError(f)`, `l.error(anything)`. Domain code returns codes (`HoursProblem`, `LocationProblem`,
  `ApiErrorKind`), not sentences.
- **Open status text** is built in the app from `openStatus.isOpen/confirmed/next` so it can be translated; it
  mirrors `describeNext` in the backend's `src/lib/open-status.ts`. Change both together.
- **Server messages** arrive in English. `AppText.serverText` translates the known ones (wrong password, rate
  limit, validation…); others are shown as sent. Add new server messages there (and to both ARB files).
- Delegates come from `material_ui` (`GlobalMaterialLocalizations.delegates`), not `flutter_localizations`, whose
  Material delegates are for the old `flutter/material.dart`.
- Shop data typed by people (names, categories, localities, timing note, rejection reason) is never translated.
- API base URL comes only from `--dart-define=API_BASE_URL`.
- **Photos are always compressed before upload** (`PhotoCompressor`, same settings as the admin's
  `src/lib/compress-image.ts` in the web repo). The compressed bytes are what the tile previews and what is uploaded.
- **Device features go behind a provider** so tests can fake them: `imagePickerProvider`, `photoCompressorProvider`,
  `locationServiceProvider`, `mapTileUrlProvider` (null = no tiles, which tests use because they have no network).
- **Map tiles:** OpenStreetMap's free tiles. Their policy needs the User-Agent (`store.apnadukaan.app`) and the
  attribution shown. They're fine for low traffic; switch to a paid tile provider if usage grows.
- **Permissions:** Android location in `AndroidManifest.xml`. iOS photo, camera and location text in `Info.plist`.
  Location is asked for only when "Use my location" is tapped.
- API errors are `{ error: { message } }`. Show `context.l10n.apiError(e)` (translated `message`). A 401 clears the
  token and returns to login.
