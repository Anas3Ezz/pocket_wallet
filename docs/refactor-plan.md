# Pocket Wallet: SOLID Review and Refactor Plan (Sprint 2, week 4)

Goal: find where each SOLID principle already holds and where it bends, then refactor in the order that makes the English + Arabic (RTL) build easiest.

## Decisions

| Topic | Decision | Why |
|---|---|---|
| Amounts in Arabic | Arabic digits and separators, label always `EGP` (`١٬٢٥٠٫٥٠ EGP`) | Amounts read naturally in Arabic; `EGP` stays the same in both languages. |
| Other numbers in Arabic | Western `0-9` for phone numbers, dates and the code countdown | Only amounts switch to Arabic digits. |
| Picking the language | In-app switch now, saved after restart | Users can choose a language that differs from the phone's. |
| Spanish (`app_es.arb`) | Remove first, in its own PR | Template leftover. The app targets Egypt: English and Arabic only. |
| Arabic font | IBM Plex Sans Arabic, bundled in `fonts/` with Inter | Pairs with Inter. Real bold weights, and no download. |
| Saving the language | `shared_preferences` (new dependency, added in step 7) | The right tool for a setting that is not secret. It can also hold the "first run" flag that fixes the iOS reinstall issue. |
| Where the switch lives | A language button on Login, a language choice in Profile | Profile cannot be reached before logging in. |

---

## Where each principle applies

### S: Single Responsibility

One class, one reason to change.

- Holds: each use case does one thing (`SendCodeUseCase`, `LogoutUseCase`, ...). Each cubit owns one screen's state.
- Bends: `otp_view.dart` (220 lines) does layout, the countdown timer, failure-to-message mapping, navigation and phone formatting (`_formatPhone`).
- Bends: all 4 screens map `Failure` to a message themselves.

### O: Open/Closed

Adding something new should not mean editing many old places.

- Holds: `Failure` is `sealed`, so every `switch` must handle every case.
- Bends: a new failure type means editing 4 switches and adding 4 strings. The same network message exists 4 times (`homeErrorNetwork`, `loginErrorNetwork`, `otpErrorNetwork`, `createPinErrorNetwork`). In Arabic it would be translated 4 times.
- Bends: `MoneyFormatter` always returns Western digits. Supporting Arabic digits means changing it, not just its callers.

### L: Liskov Substitution

Any implementation can replace its interface.

- Holds: `FakeAuthRepository` and `FakeHomeRepository` replace `AuthRepository` and `HomeRepository`, and so do the test mocks. This is what lets the Dart Frog API replace the fakes later without touching cubits. Keep it this way.

### I: Interface Segregation

No one depends on methods they do not use.

- Holds: `AuthRepository` has 5 methods, but cubits never see it. Each cubit depends only on the use cases it needs.

### D: Dependency Inversion

Depend on abstractions, wired in one place.

- Holds: cubit → use case → `abstract interface` repository, all wired in `core/di/injection.dart`.
- Bends: widgets call `getIt<AuthCubit>()` directly (`home_view.dart`, `otp_view.dart`, `create_pin_view.dart`). This hides a dependency inside the UI and ties widget tests to the global locator.

---

## Refactor plan

Each step is one small PR, in this order.

### 1. One failure message in `core/` (S, O)

- Add a `Failure` → message extension in `core/`.
- Replace the 12 screen-specific error keys with `errorNetwork`, `errorServer`, `errorUnknown`.
- Screens keep only their own messages (wrong code, weak PIN, ...).

### 2. Arabic digits in `MoneyFormatter` (O)

- `format()` takes a required `languageCode`. For `ar` it maps `0-9`, `,` and `.` to `٠-٩`, `٬` and `٫`. The label stays `EGP`.
- Keep `Decimal`. Do not use `intl`'s `NumberFormat`: it takes a `double`.
- Where `-` and `EGP` sit in RTL is checked in step 3.

### 3. RTL-safe layout

- `EdgeInsets.fromLTRB` → `EdgeInsetsDirectional.fromSTEB` (home, login, OTP, create PIN).
- `Alignment.centerLeft` → `AlignmentDirectional.centerStart` (`balance_card.dart`).
- Keep phone numbers and amounts left-to-right inside Arabic text, so `+20 10 1234 5678` is not reordered.

### 4. Split `OtpView` (S)

- Move the countdown and resend button into their own widget. The timer stays in `OtpView`.
- Rebuild only the code field and the countdown each second.
- Keep `_formatPhone` in `OtpView` until a second screen needs it.

### 5. Reusable components (S): postponed

- `LoadingButton`: only Login has a button with a spinner inside. Extract it when Send Money needs one.
- `ErrorView` with retry: done as `LoadError` in the home feature, with the Transactions screen.

### 6. `AuthCubit` through `BlocProvider` (D): postponed

The current code works, and the change adds nothing for users.

- Provide it once above `MaterialApp.router` with `BlocProvider.value`.
- Widgets use `context.read<AuthCubit>()` instead of `getIt`.

### 7. Language switch

- Domain: `AppLanguage { en, ar }` (no Flutter `Locale` in domain), a `SettingsRepository` interface, `GetLanguageUseCase` and `SaveLanguageUseCase`.
- Data: the repository implementation on `shared_preferences`.
- Presentation: `LocaleCubit`. `App` reads it and sets `MaterialApp.router(locale: ...)`.
- UI: a language button on Login and a language choice in Profile.

### 8. Build Arabic

- Add `app_ar.arb` and add `ar` to iOS `CFBundleLocalizations`.
- Use IBM Plex Sans Arabic when the locale is Arabic.
- Widget tests pumped with `Locale('ar')`: text is Arabic and the direction is RTL.
- Widget test for a transaction in Arabic: Arabic text, amount in Arabic digits, date in `0-9`.
- `DateFormat` with the `ar` locale may print Arabic digits; force `0-9` for dates.

## Out of scope

- Arabic digits for phone numbers, dates and countdowns.
- Real backend (Dart Frog).
- Profile screen (Story 6), built after this plan.
