# Apna Dukaan app — architecture

The owner app lets shop owners sign in with a username and password, see their shops,
switch between them, edit them (name, description, photos, location, contact, hours)
and add new shops for admin approval.

Two codebases:

| Part | Repo | Role |
|---|---|---|
| Backend | `apna-dukaan` (Next.js, MySQL, Plesk) | new `/api/v1/owner/*` API and admin panel screens for owners and approvals |
| App | `apna_dukaan_app` (Flutter) | Android, iOS; Chrome during development |

Decisions:

- **Accounts:** the admin creates owner accounts. There is no sign-up in the app. Owners can change their password.
- **New shops:** owners can add a shop. It stays **hidden until an admin approves it**.
  Edits to an already approved shop go live immediately.
- **Location:** a map pin on OpenStreetMap (`flutter_map`, no API key), plus "use my
  current location".

---

## 1. Backend

### 1.1 Data model changes (`prisma/schema.prisma`)

The old `Owner` model (phone + one shopId, never used in code) is **replaced**:

```prisma
model Owner {
  id           String  @id @default(cuid())
  name         String
  username     String  @unique
  passwordHash String
  phone        String?
  isActive     Boolean @default(true)
  tokenVersion Int     @default(0)   // bump to log out all devices
  shops        Shop[]

  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt
}

enum ShopStatus {
  PENDING    // created by an owner, waiting for admin
  APPROVED   // visible on the public site (if isActive)
  REJECTED
}

model Shop {
  // ...existing fields...
  ownerId        String?
  owner          Owner?     @relation(fields: [ownerId], references: [id], onDelete: SetNull)
  status         ShopStatus @default(APPROVED)  // existing shops stay live
  rejectedReason String?    @db.VarChar(500)

  @@index([ownerId])
  @@index([status])
}
```

- One owner can have many shops, and each shop has at most one owner.
- **Public site and public API show only `status = APPROVED AND isActive = true`.**
  Every public query gets the `status` filter.
- Owners can't change `verified`, `isFeatured`, `isActive` or `status`.

### 1.2 Owner authentication

- `POST /api/v1/owner/auth/login` `{ username, password }` returns `{ token, owner }`.
- The token is a JWT signed with `JWT_SECRET` and carries `aud: "owner"`, `sub: ownerId`, `ver: tokenVersion`, and a 30-day expiry.
  Admin cookies are never accepted on owner routes, and owner tokens are never accepted on admin routes.
- The app sends `Authorization: Bearer <token>`.
- `requireOwner(req)` in `src/lib/owner-auth.ts` checks the signature, the audience and the expiry, then
  loads the owner. It rejects the token if the owner is inactive or `ver` doesn't match `tokenVersion`, so the admin can
  disable an owner or force them to log out.
- Login is rate-limited per IP + username (5 tries per 15 min). An in-memory limit is enough for a single Plesk process.
- Passwords are hashed with bcrypt, using the existing `lib/password.ts`.

### 1.3 Owner API (`/api/v1/owner/*`)

All routes use the same `{ data }` / `{ error: { message, details } }` format as the rest of the API.
A shop the owner doesn't own returns **404**, not 403, so other owners' shop IDs are never confirmed.
Photo URLs are returned **absolute** (`https://apnadukaan.store/uploads/...`).

| Method | Path | Purpose |
|---|---|---|
| POST | `/owner/auth/login` | Sign in |
| GET | `/owner/me` | Current owner (used on app start) |
| POST | `/owner/me/password` | Change password `{ currentPassword, newPassword }`; bumps `tokenVersion` and returns a new token |
| GET | `/owner/shops` | My shops (all statuses) with cover photo, category, locality, status |
| POST | `/owner/shops` | Add a shop → `status = PENDING` |
| GET | `/owner/shops/:id` | Full detail: photos, category, locality, status, rejection reason |
| PATCH | `/owner/shops/:id` | Edit: name, description, categoryId, localityId, address, lat, lng, phone, whatsapp, hours (note), weeklyHours |
| POST | `/owner/shops/:id/photos` | Upload one photo (multipart `file`) |
| DELETE | `/owner/shops/:id/photos/:photoId` | Remove a photo |
| PUT | `/owner/shops/:id/photos/order` | Reorder `{ ids: [...] }`; the first photo is the cover |
| PUT | `/owner/shops/:id/open-status` | `{ open: true/false/null }`: Open/Closed for today (resets at midnight India time); null = usual hours |
| GET | `/categories`, `/localities` | Existing public endpoints, reused for pickers. Categories carry `iconUrl` (absolute, or null) |

Validation code shared with the admin routes moves to `src/lib/shops.ts`, with one Zod schema for the
editable fields.

**CORS:** only needed for the Chrome build during development. `/api/v1/owner/*`
answers `OPTIONS` and sends `Access-Control-Allow-Origin` for origins listed in
`APP_ALLOWED_ORIGINS` (e.g. `http://localhost:5000`). Phone apps don't need it.

### 1.4 Admin panel additions

- **Owners** page: create an owner (name, username, temporary password, phone), reset the password,
  deactivate the owner, and see their shops.
- **Shop edit:** an "Owner" dropdown to assign a shop to an owner.
- **Approvals** page: list `PENDING` shops with approve and reject buttons. Rejecting requires a reason, which the owner sees.

---

## 2. Flutter app

### 2.1 Packages

| Need | Package |
|---|---|
| State management, dependency injection | `flutter_riverpod` |
| Navigation, auth redirects | `go_router` |
| HTTP, interceptors, upload progress | `dio` |
| Token storage | `flutter_secure_storage` |
| Small preferences (last opened shop) | `shared_preferences` |
| Photos | `image_picker`, `cached_network_image` |
| Map + current location | `flutter_map`, `latlong2`, `geolocator` |
| Font | Plus Jakarta Sans, bundled as an asset (no runtime download) |

Models are written by hand with `fromJson` and `toJson`. There is no code generation, so the build stays simple.

### 2.2 Folder structure (feature-first)

```
lib/
  main.dart                      # ProviderScope + App
  app/
    app.dart                     # MaterialApp.router
    router.dart                  # routes + auth redirect
    theme/                       # colors, typography, component themes
  core/
    config.dart                  # API_BASE_URL from --dart-define
    network/api_client.dart      # Dio, Bearer interceptor, 401 → sign out
    network/api_exception.dart   # one error type with a user-friendly message
    storage/token_storage.dart
  features/
    auth/
      data/auth_repository.dart
      domain/owner.dart
      application/session_controller.dart   # signed-in / signed-out state
      presentation/login_screen.dart, splash_screen.dart
    shops/
      data/shops_repository.dart
      domain/shop.dart, shop_photo.dart, category.dart, locality.dart
      application/my_shops_provider.dart, current_shop_provider.dart,
                  shop_editor_controller.dart
      presentation/shops_list_screen.dart, shop_home_screen.dart,
                   shop_switcher_sheet.dart, edit_details_screen.dart,
                   photos_screen.dart, location_picker_screen.dart,
                   add_shop_screen.dart, widgets/
    account/
      presentation/account_screen.dart, change_password_screen.dart
  shared/widgets/                # buttons, text fields, empty/error states, skeletons, status chip, CategoryIcon
```

Layers: **screens → Riverpod controllers → repositories → `ApiClient`**. Screens never call
Dio directly, and repositories never hold UI state.

### 2.3 Navigation

```
/splash ── token? ── GET /owner/me ──ok──▶ resolve shops
   │                       └─401──▶ /login
   └─ no token ──────────────────▶ /login

resolve shops:  0 shops  → /shops (empty state + "Add your shop")
                1 shop   → /shop/:id
                2+ shops → /shops (list)

/shop/:id            shop home (switch-shop button in the top bar)
/shop/:id/details    edit name, category, description, contact
/shop/:id/hours      weekly opening hours + timing note
/shop/:id/photos     manage photos            (?onboarding=1 → add-shop step 2)
/shop/:id/location   map picker               (?onboarding=1 → add-shop step 3)
/shop/:id/submitted  "sent for review" (end of add-shop)
/shops/new           add a shop: step 1, details (creates the PENDING shop)
/account             profile, change password, sign out
```

- The router redirects to `/login` whenever the session is signed out. Any API
  401 clears the token, which triggers that redirect.
- **Switch shop:** tapping the shop name in the top bar opens a bottom sheet listing
  every shop (photo, name, status) and "+ Add new shop". The app remembers the last opened shop.

### 2.4 Screens and UX

- **Login:** brand header, username and password fields with show/hide, inline errors, a
  loading button, and "Forgot password? Contact Apna Dukaan" (accounts are admin-managed).
- **Shop home:** large cover photo, name, a status chip (**Live**, **Pending review**, **Rejected**
  with reason, **Hidden**), and a **profile checklist** ("Add 3 photos", "Set location",
  "Add WhatsApp number") with a progress ring. Below that are tappable cards: Details, Photos,
  Location, Contact, Opening hours. There's also a "View on website" link.
- **Open / closed** (live shops only): a card at the top of the shop home, "Are you open right now?", with two big
  buttons, **Open** and **Closed**. The choice lasts until midnight (India time). The card shows what customers
  see ("Likely open · Closes at 9:00 PM"), plus "Use my usual hours" to clear the choice. Rules are in the backend's
  `src/lib/open-status.ts`; the app shows the server's `openStatus` and doesn't compute it itself.
- **Opening hours:** one card per day with an Open/Closed switch, time buttons (system time picker), "Add a break",
  and the shortcuts "Same as Monday every day" and "Open 24 hours". A new schedule starts as Mon–Sat 9–9.
  The old free-text hours field is now a "timing note" on this screen.
- **Edit screens:** one topic per screen, a Save button pinned to the bottom (disabled until
  something changes), a "discard changes?" prompt when leaving, and a success message.
- **Photos:** grid with long-press drag to reorder (the first photo is the cover), per-photo upload progress,
  and tap for View, Make cover or Delete (with a confirm; undo was dropped because deleting can't be undone on the server). Images are made smaller on the device before upload
  (longest side 1280 px, JPEG quality 75, EXIF/GPS removed), so uploads are fast on slow networks and
  pages load fast for customers. The preview shows the compressed photo and its size.
- **Location:** full-screen map with a fixed centre pin (move the map, not the pin), a
  "Use my current location" button, and confirm. Location permission is requested only here, with an explanation shown first.
- **Add shop:** three steps (Details → Photos → Location), then a "Sent for review" screen.
  The shop is created at the end of step 1 (photos need a shop id), and steps 2 and 3 can be skipped.
- **Everywhere:** skeleton loaders instead of spinners, pull to refresh, friendly offline and
  error states with Retry, large touch targets, light haptics on save.

**Visual style:** Material 3. The indigo seed matches the website, with a warm accent for
calls to action. Rounded 16 px cards, soft shadows, and Plus Jakarta Sans (Devanagari falls back to the
system font). Text is kept out of images.

**Language:** English (default) and Hindi. The owner picks it from a button on the login screen or from
Account → Language; it's saved on the device (SharedPreferences) and loaded before the first frame. All app
text is in `lib/l10n/app_en.arb` / `app_hi.arb` (gen-l10n). Times in Hindi use the part of the day
("सुबह 9:00", "शाम 6:30", "रात 9:00"). Known server error messages are translated in the app; shop data typed by
people is shown as entered.

### 2.5 Configuration

```
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000
flutter build apk     --dart-define=API_BASE_URL=https://apnadukaan.store
```

---

## 3. Build order

Status is tracked in [HISTORY.md](HISTORY.md). Steps 1–3 were done on 2026-12-12, and step 4 on 2026-12-13.


1. **Backend:** schema, owner auth, owner shop API, CORS; then the admin Owners page, owner
   assignment and the Approvals page.
2. **App foundation:** theme, router, API client, splash, login, session.
3. **Shops:** list, switcher, shop home, edit details.
4. **Photos, location, add shop.**
5. **Polish:** account and password, empty and error states, widget tests.

## 4. Deploying the schema change

`prisma db push` on Plesk adds the new `Owner` columns, the `Shop.ownerId` / `status` columns and
the enum. Existing shops get `status = APPROVED`, so nothing disappears from the site. The old
`Owner` table has no data and no code using it. If the import copied any rows, they're phone-only,
with no passwords, and are recreated as proper accounts from the admin panel.
