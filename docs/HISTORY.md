# History

The newest entry comes first: what changed, why, and anything a future agent needs to know.

## 2026-12-12 — First Android release APK

- Added `android.permission.INTERNET` to the main manifest. Without it, release builds have no network access.
- `flutter build apk --release` works (the first run downloads SDK platforms 35/36 and CMake). The APK is still
  signed with the **debug key**, so it's fine for installing directly but not for the Play Store. A release keystore +
  `key.properties` is still to do.

## 2026-12-12 — App foundation and shop management (steps 2 and 3)

- **Foundation:** Riverpod 3, go_router 18 (auth redirect from `sessionProvider`), dio `ApiClient` with Bearer token
  and a friendly `ApiException`, a secure token store, Material 3 theme in brand indigo with bundled Plus Jakarta Sans
  (`assets/fonts`, OFL).
- **Screens:**
  - splash (Retry when offline)
  - login (inline errors, autofill, "signed out" notice)
  - My shops (skeletons, pull to refresh, empty state). With one shop the app goes straight to it.
  - shop home (cover, status banner for Live / Pending / Changes needed / Hidden, profile checklist, section cards,
    switch-shop sheet, "View on Apna Dukaan")
  - edit details and add shop: one form, with Save enabled only when something changed, a discard prompt, and
    server field errors shown on the matching fields. PATCH sends only the changed fields.
  - account and change password.
- **Verified:**
  - `flutter analyze` is clean, and 8 widget and unit tests pass. They cover sign in, auto-opening the only shop,
    the list, an edit that sends only `{name}`, and an expired token.
  - The repositories were run once against the real backend (throwaway MySQL) to check that the JSON parses, including
    401 handling and 422 messages.
  - Screens were checked visually through golden renders. `flutter build web` succeeds.
- **Gotcha:** Flutter 3.50 moved Material to `package:material_ui`. See AGENTS.md conventions.

## 2026-12-12 — Backend for the app is ready (in the web repo)

- The owner API (`/api/v1/owner/*`) and the admin Owners and Approvals pages were built in `apna-dukaan`.
  The contract is in that repo's `docs/API.md`. Test owner accounts are created at `/admin/owners`.
- Chrome dev builds can call the API from any `http://localhost:*` origin when the backend runs in dev mode.

## 2026-12-12 — Architecture

- Wrote [ARCHITECTURE.md](ARCHITECTURE.md). Decisions: admin-created accounts (no sign-up), owner-added
  shops wait for approval, map pin through OpenStreetMap (`flutter_map`), Riverpod + go_router + dio.

## 2026-12-12 — Project setup

- Renamed from the `hello_flutter_app` template: display name "Apna Dukaan", package `apna_dukaan_app`,
  app ID `store.apnadukaan.app` (Android namespace, applicationId and Kotlin package; iOS bundle ID).
- Added the web platform (tab title and manifest name "Apna Dukaan") for development in Chrome.
- Initialised git. The remote is `https://shubham-singh-ind@github.com/shubham-singh-ind/apna-dukaan-app.git`
  (the GitHub repo still has to be created by the user).
