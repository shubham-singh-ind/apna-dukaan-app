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

Steps 2 and 3 of ARCHITECTURE §3 are done: theme, router, API client, login, session, my shops, switching shops, shop home,
editing details and adding a shop. **Next is step 4:** photos (upload, reorder, delete), the map location picker, and
richer add-shop steps. On the shop home, the Photos and Location cards and the checklist items currently show a
"coming in the next update" message. Search for `_comingSoon` in `shop_home_screen.dart`.

## Where things are

```
lib/main.dart                        ProviderScope (retry disabled) → ApnaDukaanApp
lib/app/app.dart, router.dart        MaterialApp.router; all auth redirects live in router.dart `redirect`
lib/app/theme/                       AppColors (brand indigo #4F46E5), AppTheme (Plus Jakarta Sans, M3)
lib/core/config.dart                 API_BASE_URL (--dart-define), default https://apnadukaan.store
lib/core/network/                    ApiClient (dio; unwraps {data}; 401 → session.handleUnauthorized), ApiException
lib/core/storage/token_storage.dart  SecureTokenStorage (flutter_secure_storage) / MemoryTokenStorage (tests)
lib/core/providers.dart              tokenStorageProvider, apiClientProvider
lib/features/auth/                   AuthRepository, SessionController (sessionProvider: SignedIn/SignedOut), splash, login
lib/features/shops/                  Shop/ShopInput models, ShopsRepository, MyShopsController (myShopsProvider,
                                     shopByIdProvider, catalogProvider), list/home/form/switcher screens
lib/features/account/                account + change password
lib/shared/widgets/                  AppLogo, StatusChip, ErrorView/EmptyState/MessageBanner, Skeleton, ShopImage
test/                                widget flow tests with fakes (test/support/fakes.dart) + unit tests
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
- Models are written by hand with `fromJson`/`toJson`. There is no code generation.
- API base URL comes only from `--dart-define=API_BASE_URL`.
- API errors are `{ error: { message } }`. Show `message` to the user. A 401 clears the token and returns to login.
