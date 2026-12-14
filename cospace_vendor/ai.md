# 🤖 AI Development Guide — Co-Working Space Vendor App

> **This file is the single source of truth for any AI assistant working on this project.**
> Send this file to the AI before starting any task so it understands the full context.

---

## 📌 Project Identity

| Key              | Value                                                                           |
| :--------------- | :------------------------------------------------------------------------------ |
| **App Name**     | `CoSpace Vendor App` (Co-Working Space & Meeting Room Reservation — Vendor App) |
| **Package**      | `cospace_vendor`                                                                |
| **Version**      | `1.0.0+1`                                                                       |
| **Flutter SDK**  | `^3.5.3+`                                                                       |
| **Architecture** | **MVVM** (Model → View → ViewModel)                                            |
| **State Mgmt**   | `flutter_bloc` with **Cubit + Equatable**                                      |
| **Backend**      | **Firebase** (Cloud Firestore, project: `cospacecustomer`)                      |
| **Auth**         | **NO AUTHENTICATION** (Direct access without login/signup)                     |
| **Languages**    | Arabic (AR) + English (EN) — full i18n via `flutter_gen/gen_l10n`               |
| **Themes**       | Light Mode + Dark Mode via `ThemeCubit`                                        |
| **Design Base**  | Figma **393 × 852** via `flutter_screenutil`                                   |

---

## 🏗️ Architecture Rules (MUST FOLLOW)

### MVVM Pattern — Every Feature Has 4 Folders:
```
features/<feature_name>/
├── model/          → Data models (Equatable) + Repository (Firestore logic)
├── view/           → Screens (StatefulWidget / StatelessWidget)
├── view_model/     → Cubit + State classes
└── widgets/        → Small, reusable UI components for this feature
```

### Strict Layer Separation:
1. **View** → NEVER calls Firebase/Firestore, Geolocator, or ImagePicker directly. Only talks to Cubit.
2. **ViewModel (Cubit)** → Calls Repository / Service methods. Emits States.
3. **Model (Repository)** → Handles all Firestore operations through `FirebaseService`.
4. **Services** → Wraps device hardware & third-party APIs (`LocationService`, `ImagePickerService`, `NotificationService`).
5. **No business logic in View files** — calculations, validations, and async calls go in Cubit or Repository.

---

## 📦 Mandatory Stack & Wrappers

| Package                         | Purpose                                              | Wrapper                                  |
| :------------------------------ | :--------------------------------------------------- | :--------------------------------------- |
| `flutter_bloc + equatable`      | State management                                     | `Cubit<State>` in `view_model/`          |
| `cloud_firestore`               | Categories, venues, reservations, notifications      | `Repositories` + `FirebaseService`       |
| `geolocator`                    | Automatic GPS coordinates extraction                 | `LocationService` in `core/services/`    |
| `image_picker`                  | Camera & gallery image picking                       | `ImagePickerService` in `core/services/` |
| `flutter_local_notifications`   | Real-time local notifications on booking             | `NotificationService` in `core/services/`|
| `shared_preferences`            | Theme & language persistence                         | `CacheHelper` + `AppLocalKeys`           |
| `shimmer`                       | Loading skeletons                                    | `AppShimmer` in `shared/`                |
| `flutter_screenutil`            | Responsive sizing (393×852)                          | `.w`, `.h`, `.r`, `.sp`                  |
| `intl`                          | Date & time formatting                               | `DateExtensions`                         |

**⚠️ NEVER import packages directly in View files. Always use the project wrappers.**

---

## 📂 Full Folder Structure

```
lib/
├── main.dart                     → Firebase.initializeApp, CacheHelper.init, NotificationService.init
├── app.dart                      → ScreenUtilInit, ThemeCubit, LocaleCubit, MultiBlocProvider
├── firebase_options.dart         → Firebase options connecting to `cospacecustomer`
├── l10n/                         → app_ar.arb, app_en.arb
│
├── core/
│   ├── constants/
│   │   ├── app_colors.dart       → Light & Dark color palette
│   │   ├── app_constants.dart    → maxSeats=6, minRooms=1, 5 fixed time slots, collections
│   │   ├── app_enums.dart        → LocationStatus, ImageSourceType
│   │   ├── app_fonts.dart        → Font sizes (.sp) and weights
│   │   ├── app_icons.dart        → Centralized IconData references
│   │   └── app_sizes.dart        → Padding, spacing, radius, button heights
│   │
│   ├── services/
│   │   ├── firebase_service.dart     → Singleton: Firestore refs
│   │   ├── location_service.dart     → GPS permissions & current coordinates fetch
│   │   ├── notification_service.dart → Local notification setup & dispatcher
│   │   └── image_picker_service.dart → Camera & gallery image acquisition
│   │
│   ├── storage/
│   │   ├── cache_helper.dart         → SharedPreferences wrapper
│   │   └── local_keys.dart           → Storage key constants
│   │
│   ├── theme/
│   │   ├── app_theme.dart            → Light & Dark ThemeData definitions
│   │   └── theme_cubit.dart          → Theme toggle + persistence
│   │
│   └── utils/
│       ├── extensions/
│       │   ├── context_extensions.dart → colorScheme, textTheme, l10n, showSnackBar
│       │   ├── date_extensions.dart    → toFirestoreDate(), toReadableDate()
│       │   └── string_extensions.dart  → capitalize, validation helpers
│       └── locale_cubit.dart         → AR/EN toggle + persistence
│
├── features/
│   ├── categories/       → Manage workspace categories (Add & Delete)
│   ├── venues/           → Add venue with auto GPS & camera/gallery image, list venues
│   ├── bookings/         → View booked meeting rooms, seats, dates & slots
│   └── notifications/    → Real-time booking stream listener & local notification trigger
│
└── shared/
    ├── app_shimmer.dart         → Shimmer skeleton
    ├── custom_button.dart       → Primary action button
    ├── custom_text_field.dart   → Styled text input
    └── empty_error_states.dart  → EmptyStateWidget & ErrorStateWidget
```

---

## 🧱 Clean Code Rules (MANDATORY)

### Naming Conventions:
- **Files:** `snake_case.dart` (e.g., `categories_cubit.dart`, `venue_model.dart`)
- **Classes:** `PascalCase` (e.g., `CategoriesCubit`, `VenueModel`)
- **Functions:** `camelCase` — descriptive names revealing intent (e.g., `fetchCurrentLocation()`, `addNewVenue()`)
- **Constants:** `camelCase` in `AppConstants` class

### Single Responsibility (SRP):
- Each Widget file = 1 widget purpose
- Each Cubit = 1 feature's state management
- Each Repository = 1 feature's data operations
- Hardware services (`geolocator`, `image_picker`, `local_notifications`) live in `core/services/`

### State Pattern — Every Cubit must have these states:
```dart
Initial → Loading → Success/Loaded → Error
```
- Use `AppShimmer` during `Loading`
- Use `EmptyStateWidget` when data is empty
- Use `ErrorStateWidget` with retry on `Error`

### Constants — NEVER hardcode:
- Colors → `AppColors`
- Sizes/padding → `AppSizes`
- Font sizes → `AppFonts`
- Icons → `AppIcons`
- Domain values (max seats, fixed slots) → `AppConstants`

---

## 🎨 Theming Rules

- Support **Light Mode** and **Dark Mode** via `ThemeCubit`.
- Always use `context.colorScheme.xxx` — never raw colors in Views.
- Same design language and color tokens as Customer App.

---

## 📱 Responsive Design Rules

- Design base: **393 × 852** (set in `ScreenUtilInit`)
- Width → `.w` | Height → `.h` | Font → `.sp` | Radius → `.r`
- Text scaling locked: `textScaler: TextScaler.noScaling` in `MaterialApp.builder`
- All spacing values come from `AppSizes`

---

## 🌍 Localization (i18n) Rules

- ALL user-facing text → `context.l10n.keyName` from ARB files
- **NEVER** hardcode Arabic or English strings in Dart files
- Alignment → always use `start`/`end` (not `left`/`right`)
- Use `EdgeInsetsDirectional` instead of `EdgeInsets`
- Use `CrossAxisAlignment.start` instead of `.left`
- Use `TextAlign.start` instead of `.left`

---

## 🔒 Permissions & Safety Rules

1. **Automatic Geolocation Only:**
   - Vendor is **strictly prohibited from typing manual coordinates**.
   - GPS coordinates must be queried from `LocationService` via device GPS.
2. **Camera & Gallery:**
   - Ask for runtime permissions and provide graceful feedback if denied.
3. **Local Notification Stream:**
   - Listen to `vendor_notifications` collection.
   - Fire a local notification with sound/heads-up banner when a new unread booking arrives.
4. **Memory safety:**
   - Cancel ALL `StreamSubscription` in Cubit's `close()` method.

---

## 📋 Shared Firestore Collections

| Collection              | Purpose                                                      |
| :---------------------- | :----------------------------------------------------------- |
| `categories`            | Workspace categories (`id`, `name`)                          |
| `venues`                | Co-working spaces (`id`, `name`, `roomsCount`, `lat`, `lng`) |
| `reservations`          | Bookings made by customers (keyed by `uniqueSlotLockId`)     |
| `vendor_notifications`  | Real-time booking alerts dispatched by customer app          |

---

## 📝 Checklist Before Every PR

- [ ] `flutter analyze` → zero issues
- [ ] `flutter test` → all pass
- [ ] All new strings added to both `app_en.arb` AND `app_ar.arb`
- [ ] `flutter gen-l10n` runs without errors
- [ ] No hardcoded colors, sizes, strings, or magic numbers
- [ ] Every new Cubit has all 4 states: Initial, Loading, Success, Error
- [ ] StreamSubscriptions cancelled in `close()`
- [ ] Responsive units used (`.w`, `.h`, `.sp`, `.r`)
- [ ] RTL-safe alignment (`start`/`end`, `EdgeInsetsDirectional`)
