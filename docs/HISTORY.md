# History

The newest entry comes first: what changed, why, and anything a future agent needs to know.

## 2026-12-18 — Server moved to apnadukaan.co.in

- The web app moved from `apnadukaan.store` to `apnadukaan.co.in`, and the old domain no longer resolves, so
  installed builds can't reach the server. `apiBaseUrl` in [config.dart](../lib/core/config.dart) now defaults to
  `https://apnadukaan.co.in`; owners need the new APK. The app ID `store.apnadukaan.app` is unchanged on
  purpose (changing it would make Android treat it as a different app, so updates wouldn't install over it).

## 2026-12-13 — Brand badge in the app

- The project owner's round badge is now `assets/brand/logo.png` (256 px, plus `2.0x/` and `3.0x/`), registered
  in `pubspec.yaml`. `AppLogo` shows it.
- Shown on the splash (160 px; the separate title was dropped because the badge has the name), the login header
  (88 px), and at the top left of the home screen: the shop home when there's no back button, and the shops list.
- **The launcher icon is unchanged** (`assets/icon/`), as asked.

## 2026-12-13 — Category icons

- The server now has an uploaded icon per category (admin → Categories); `/categories` and the shop's `category`
  carry `iconUrl` (absolute URL, or null). `CategoryRef.iconUrl` reads it (older servers without it → null).
- [CategoryIcon](../lib/shared/widgets/category_icon.dart) shows it with `Image.network` (icons are 256 px, so the
  memory cache is enough), or `Icons.category_outlined` when there is none or it fails to load.
- Shown in the category picker of the shop form and next to the category in Shop details on the shop home.
- Tests: the fake catalog has a category with an icon; the add-shop flow checks the picker shows both kinds and
  picks it; a unit test covers `CategoryRef.fromJson`. Checked in the web build against a local server.

## 2026-12-13 — Smaller photos before upload

- **Why:** shop photos were uploaded at up to 1600 px / quality 80 (often 300 KB – 1 MB, PNGs much more), slow on
  mobile data and for customers on low-end phones.
- **Now:** every picked photo goes through [PhotoCompressor](../lib/core/images/photo_compressor.dart): longest
  side at most **1280 px**, **JPEG quality 75**, transparency → white, no EXIF (so no GPS location is shared).
  Typical result 60–200 KB. Decoding/scaling use dart:ui (works on web); JPEG encoding uses `package:image`
  in a background isolate (`compute`; inline on web). The picker still does a native first pass (1600 px).
- **Preview = upload:** the uploading tile shows the compressed image and its size ("107 KB"); a message says
  how much smaller the photos got ("Made smaller for faster upload: 8.4 MB → 620 KB", also in Hindi).
  Files are uploaded as `<name>.jpg`. Photos the device can't decode (e.g. some HEIC) show the "not an image" message.
- The admin panel does the same in the browser (web repo, same date).
- **Tests:** `test/compressor_test.dart` (3000×2000 photo → 1280×853 JPEG, <¼ the size; transparency → white);
  widget tests use a pass-through `FakePhotoCompressor`.

## 2026-12-13 — App icon

- New launcher icon: an orange shop with a map pin, an "OPEN" sign and a chat bubble on dark navy (made by the
  project owner). Sources are in `assets/icon/`; the Gemini watermark was painted out.
- `flutter_launcher_icons` (dev dependency, config at the end of `pubspec.yaml`) generates Android (legacy +
  adaptive), iOS (alpha removed, as the App Store needs) and web icons/favicon; the web manifest colours now match.
- **Android adaptive icon:** the tool insets the foreground 16%, so the artwork shows at 68% size, safe from
  circle/squircle masks. The background is the artwork's own radial gradient stretched to match, so there is no
  visible edge. [tool/icon_layers.py](../tool/icon_layers.py) builds the three source files.
- Gotcha: the tool also edits `ios/Runner.xcodeproj/project.pbxproj` (wrong value for
  `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS`); that change was reverted.

## 2026-12-13 — App language: English or Hindi

- **What:** the owner can switch the whole app between English (default) and Hindi at any time: a language
  button on the login screen (so it can be chosen before signing in) and **Account → Language**. The choice is
  saved on the device (`shared_preferences`) and loaded in `main()` before the first frame, so there's no flash
  of English. Switching rebuilds the app at once.
- **How:**
  - gen-l10n with `lib/l10n/app_en.arb` (template) and `app_hi.arb`, about 250 strings; `l10n.yaml`.
  - [l10n.dart](../lib/l10n/l10n.dart): `context.l10n` and `AppText` for text built from data (times, days,
    weekly hours, open status, errors).
  - [language.dart](../lib/core/settings/language.dart): `AppLanguage`, `LanguageStore`, `languageProvider`;
    [language_sheet.dart](../lib/features/settings/presentation/language_sheet.dart).
  - Domain code returns codes instead of English: `WeeklyHours.validate()` → `HoursProblem`,
    `LocationFailure.problem`, `ApiException.kind`/`fromServer`. `WeeklyHours.formatTime/formatDay/dayNames`
    were removed (use `AppText`).
  - Open status text is built from the new `openStatus.next` field (backend, same date); with an older server
    the app falls back to the server's English `detail`.
  - Known server error messages are translated (`AppText.serverText`); unknown ones are shown as sent.
  - Material's own text (dialog buttons, time picker) comes from `material_ui`'s delegates.
- **Also:** the "remove break" button now sits in a fixed 48 px slot, so both time rows line up.
- **Tests:** `test/language_test.dart` (pick Hindi on login → Hindi validation, server error, shop home; saved
  language used at start; switch back from Account); unit tests for Hindi times, status lines and errors.

## 2026-12-13 — Open / closed today and weekly opening hours

- **Why:** customers on the website now see whether a shop is open (backend HISTORY, same date). Owners need an
  easy way to say so.
- **Shop home:** [OpenNowCard](../lib/features/shops/presentation/widgets/open_now_card.dart), shown for live
  shops: "Are you open right now?", with big **Open** / **Closed** buttons that respond at once while saving. It shows
  "Customers see: …" and offers "Use my usual hours" (clears the choice) and "Add/Edit opening hours".
  The choice resets at midnight India time (server rule). New "Opening hours" summary card and a checklist item.
- **Hours screen** ([opening_hours_screen.dart](../lib/features/shops/presentation/opening_hours_screen.dart),
  route `/shop/:id/hours`): per-day switch, time buttons using the system time picker (a 00:00 close is saved as
  "24:00"), "Add a break", "Same as Monday every day", "Open 24 hours", timing note, "Remove weekly hours". A new
  schedule starts as Mon–Sat 9 AM–9 PM.
- **Model:** `WeeklyHours` (same JSON as the backend), `OpenStatus`, `Shop.weeklyHours/openNow/openStatus`.
  The free-text hours field moved off the details form and onto the hours screen as a "timing note".
- **API:** `ShopsRepository.setOpenNow` → `PUT /owner/shops/:id/open-status`; hours are saved with the usual PATCH.
- **Tests:** `test/open_status_test.dart` (tap Open then "Use my usual hours"; start from common hours, open Sunday, save), WeeklyHours unit test; older flow tests
  scroll past the new card.

## 2026-12-13 — Photos, map location and add-shop steps (step 4)

- **Photos** ([photos_screen.dart](../lib/features/shops/presentation/photos_screen.dart)):
  - add from the gallery (several at once) or the camera (camera not offered on web)
  - resized on the device to at most 1600 px at quality 80, then uploaded one at a time with a progress ring per
    photo, and Retry/Remove if an upload fails
  - long-press and drag to reorder (the dropped photo takes the target's place); tap a photo to View, Make cover
    or Delete (with a confirm)
  - limit of 10 photos (`Shop.maxPhotos`)
  - reordering updates the screen at once and rolls back if the server refuses
- **Map location** ([location_picker_screen.dart](../lib/features/shops/presentation/location_picker_screen.dart)):
  - flutter_map with OpenStreetMap tiles and a fixed centre pin: you move the map, not the pin
  - zoom buttons, and "Use my location" through [LocationService](../lib/core/location/location_service.dart)
    (permission, location turned off, or blocked → message with a Settings button)
  - Save sends `PATCH {lat, lng}` rounded to 6 decimals
  - the shop home shows a small map preview ([location_preview.dart](../lib/features/shops/presentation/widgets/location_preview.dart))
- **Add-shop flow:** the form is step 1 ("Next: add photos") and creates the PENDING shop. Then
  `/shop/:id/photos?onboarding=1` → `/shop/:id/location?onboarding=1` (each can be skipped) → `/shop/:id/submitted`
  ("Sent for review", with what's done) → shop home. The step indicator and bottom bar are in
  `widgets/onboarding_steps.dart`.
- **Router:** deep links and refreshes on web now survive the splash screen (`/splash?from=…`). Before this, they
  always landed on /shops.
- **Permissions:** Android location; iOS `NSPhotoLibraryUsageDescription`, `NSCameraUsageDescription` and
  `NSLocationWhenInUseUsageDescription`.
- **Packages:** image_picker, flutter_map, latlong2, geolocator.
- **Verified:**
  - analyze is clean and 12 tests pass. New ones cover: add photos, make cover, delete; drag to reorder; use my
    location and save; the whole add-shop flow.
  - The web build was driven in headless Chrome against the real backend (throwaway MySQL):
    - sign in
    - map with real tiles, using Chrome's location override
    - drag the map, then save (checked in the DB)
    - map preview
    - Make cover and drag to reorder (order checked in the DB)
    - a real file upload: a 6016 px, 7.8 MB JPEG was resized to 1600 px and 113 KB, then got 201
  - Bugs found this way and fixed: drag forward was a no-op; photo tiles shrank because of the highlight border;
    deep links were lost.
  - Not tested on a real phone yet (camera, Android/iOS permission prompts).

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
