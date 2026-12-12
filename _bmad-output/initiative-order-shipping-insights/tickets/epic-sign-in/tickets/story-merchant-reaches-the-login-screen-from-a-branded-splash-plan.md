---
title: 'Merchant reaches the login screen from a branded splash'
type: feature
ticket: '1'
created: '2026-12-12'
status: built
baseline_revision: '2d10a51d0c9edb4ff13f91071dc5cf8589bf8467'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md
  - _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md
  - figma/login.png
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** E01-REQ-01, E01-REQ-02, INV-1, INV-2, INV-3, INV-4, INV-5, OKR-1

**Problem:** The repo is the `flutter create` starter with a stray `material_ui` dependency. There is no theme, router, config, crash net, splash or login screen for later stories to build on.

**Approach:** Replace the starter with the app shell (DESIGN.md theme with bundled Inter, `go_router` at `/splash`, config from `--dart-define-from-file`, the three error hooks) and the two `features/auth` views. Login validation lives in a `LoginCubit` (the name story 1.2 uses); a valid submit makes no network call.

**Decisions (user, 2026-12-12):**
- Brand slot is a bold text wordmark of `MERCHANT_BRAND_NAME` in `ink-logo`, in one `BrandSlot` widget, no image asset, shown on splash and at the top of login. The README story (epic status-push) states why: the brief names no merchant, so the slot is configurable and the demo ships a neutral wordmark. This story writes no README.
- The splash has no minimum duration. It leaves for `/login` as soon as its startup work completes.
- After the build, the user reversed the `material_ui` removal: Flutter 3.50.1 deprecates `package:flutter/material.dart` in favour of `material_ui`, so the app keeps `material_ui` and imports it everywhere. This overrides the story's "AD-1, No material_ui" line.
- If `MOCK_BASE_URL` or `MERCHANT_BRAND_NAME` is empty at startup, `main` shows a plain error screen telling the developer to run with `--dart-define-from-file=config/dev.json`.

## Boundaries & Constraints

**Always:** INV-1 Flutter. INV-2 every color, text style and radius from one `ThemeData` plus an `AppColors` `ThemeExtension`; Inter from bundled assets; "Powered by curfox.lk" on splash and login. INV-3 validation rules in `LoginCubit`, not widgets. INV-4 `FlutterError.onError` logs, `PlatformDispatcher.instance.onError` logs and returns true, `ErrorWidget.builder` shows a plain fallback in release. INV-5 `MOCK_BASE_URL` and `MERCHANT_BRAND_NAME` only from `--dart-define-from-file`; `config/dev.json` ignored, `config/dev.example.json` committed. `///` doc comments on every public class, method and widget. Cubits only (AD-1).

**Never:** No network call on submit (story 1.2 wires it). No `SessionCubit`, Remember me persistence or session restore (story 1.3). No "Forgot password?" link. No hex values in widgets. No `ChangeNotifier`, Provider, Riverpod, `get_it`, freezed or `google_fonts`. Do not touch `android/` or `ios/` native code beyond what `flutter pub get` changes.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| E01-REQ-01 | Launch | Config names a brand | Splash shows brand slot and name, then `/login` | No error expected |
| E01-REQ-02 | Empty submit | Both fields empty, tap Log In | "Enter your email." and "Enter your password." | Errors under fields |
| E01-REQ-02 | Bad email | `nadeesha@`, password set | "Enter a valid email." | Error under email |
| E01-REQ-02 | Live re-validate | After failed submit, type a valid email | Email error clears as typed | No error expected |
| E01-REQ-02 | Before first submit | Typing into empty fields | No errors shown | No error expected |
| E01-REQ-02 | Keyboard | Next in email, done in password | Focus moves to password; done submits | No error expected |
| E01-REQ-02 | Eye toggle | Tap eye twice | Visible, then obscured | No error expected |
| E01-REQ-02 | Fields | Login opens | Email field (email keyboard, `AutofillHints.email`), password field (obscured, `AutofillHints.password`), both inside one `AutofillGroup`; Remember me checkbox; Log In button | No error expected |
| E01-REQ-02 | Valid submit | Valid email and password | Submission status becomes `submitted`; no network call | No error expected |
| INV-4 | Build throws in release | Widget throws in `build` | Plain fallback screen, no red screen | Logged |
| INV-5 | Config missing | `MOCK_BASE_URL` or `MERCHANT_BRAND_NAME` empty | Plain screen naming the missing keys and the `--dart-define-from-file` command | No crash |
| INV-5 | Ignore | `config/dev.json` created | Not listed by `git status` | n/a |

</frozen-after-approval>

## Code Map

- `pubspec.yaml` -- remove `material_ui`; add `flutter_bloc ^9.1.3`, `equatable ^3.0.0`, `go_router ^18.2.0`; dev `bloc_test ^10.0.2`; declare Inter (400, 500, 700, 800) and `assets/images/`.
- `lib/main.dart` -- starter app, imports `material_ui`. Replace entirely.
- `test/widget_test.dart` -- counter test. Replace.
- `.gitignore` -- add `/config/dev.json`. Firebase config lines belong to story 1.3.
- Inter TTFs: copy from the local `@expo-google-fonts/inter` 0.4.2 package in the pnpm store (Google Fonts static builds, OFL 1.1) into `assets/fonts/`, with its `LICENSE_FONT` as `assets/fonts/OFL.txt`.
- `figma/assets/illustration-delivery-640.png`, `icon-password-lock.png` -- copy to `assets/images/` (DESIGN asset map says commit them).

## Tasks & Acceptance

**Execution:**
- [x] `pubspec.yaml`, `.gitignore`, `config/dev.example.json`, `assets/` -- deps, fonts, images, ignore rule, placeholder config.
- [x] `lib/core/config/app_config.dart`, `config_result.dart` -- `AppConfig` read with `const String.fromEnvironment(...)` per key (non-const reads are unreliable in AOT); a pure `parseConfig(baseUrl, brandName)` returns sealed `ConfigLoaded(AppConfig) | ConfigMissing(keys)`.
- [x] `lib/core/config/config_error_app.dart` -- plain app shown for `ConfigMissing`.
- [x] `lib/core/errors/crash_handlers.dart` -- `installCrashHandlers({required bool isRelease})` sets the three hooks; testable.
- [x] `lib/core/errors/fallback_error_screen.dart` -- the plain fallback widget.
- [x] `lib/app/theme/app_colors.dart`, `app_theme.dart` -- `AppColors` extension and `buildAppTheme()` from DESIGN tokens (input underline, filled gradient button support, checkbox, text theme).
- [x] `lib/app/router.dart` -- `GoRouter buildRouter()` with `/splash` initial and `/login`; paths as `AppRoutes` constants. Story 1.2/1.3 add a `SessionCubit` parameter and `redirect`.
- [x] `lib/app/app.dart` -- `ParallaxApp` (stateful): builds the router once in `initState`, `RepositoryProvider<AppConfig>` above `MaterialApp.router`.
- [x] `lib/core/widgets/brand_slot.dart`, `powered_by_footer.dart`, `gradient_button.dart` -- shared widgets.
- [x] `lib/features/auth/cubit/login_cubit.dart`, `login_state.dart`, `login_validators.dart` -- validation, form state, sealed `LoginSubmission` (`idle | submitted`) that 1.2 extends with `submitting` and `failure`.
- [x] `lib/features/auth/view/splash_screen.dart`, `login_screen.dart` -- the two views.
- [x] `lib/main.dart` -- install crash handlers, parse config, `runApp`.
- [x] `test/` -- `bloc_test` for `LoginCubit`; unit tests for validators, `parseConfig` both cases, and `installCrashHandlers` (all three hooks set, async handler returns true, release builder returns the fallback); widget tests for each matrix row including the field properties and `AutofillGroup`; a 1.3 text scale test on a 412x915 surface.

**Acceptance Criteria:**
- E01-REQ-02: WHEN the merchant presses done in the password field, the login form shall run the same submit as the Log In button.
- E01-REQ-02: The eye icon button shall carry a semantic label that names its action.
- E01-REQ-02: Every tappable control on login shall measure at least 48x48dp.
- E01-REQ-02: WHILE the system text scale is 1.3, the login screen shall render without overflow.
- AD-1 (amended by user decision): every Material import shall come from `package:material_ui/material_ui.dart`, and `flutter analyze` shall report no deprecations.
- OKR-1: The splash and login screen shall run on the Android emulator.

## Implementation Notes

- Decision (user, 2026-12-12, after build): Flutter 3.50.1 deprecates `package:flutter/material.dart` in favour of `package:material_ui/material_ui.dart`, the official Material package from flutter/packages. The user chose to restore `material_ui ^1.1.0` and switch every import, so `flutter analyze` is clean. This overrides the story's "AD-1, No material_ui" line; the spine's Stack note "Removed: material_ui" and the memlog decision are wrong and need a docs fix.
- Spacing and radius constants live in `AppSpacing` and `AppRadii` in `lib/app/theme/app_theme.dart`, next to the theme they feed, so widgets never hold raw values. `AppColors` also carries the button gradient and glow.
- Remember me label keeps the Figma casing "Remember Me" (EXPERIENCE keeps Figma labels as drawn).
- The 1.3 text scale and tap target tests run with the test font, which is wider than Inter, so they are stricter than the device.

- After review, patches 2, 3, 4, 7, 8, 9, 10, 11 and 13 were applied by the implementer; `flutter analyze` clean, 39 tests pass.
- User request (relayed, 2026-12-12): React Native comparisons, story numbers, future-work notes and planning IDs removed from every comment in `lib/` and `test/`. AGENTS.md updated to forbid them, with the user's direct approval.
- Skills review (the six on the story's Skills line, loaded after the build): added a go_router `errorBuilder` showing the fallback screen for unknown paths, with a test; moved tests to mirror `lib/` folders; enabled `strict-casts`, `strict-inference` and `strict-raw-types` (no new issues; `dart fix --dry-run` finds nothing). Spine overrides kept: Cubit not `ChangeNotifier`, feature-first folders, no `freezed`, `get_it` or `mockito`. AGENTS.md now requires loading story skills before planning.
- Emulator (Pixel_10_Pro, debug): login renders as the Figma; empty submit shows both errors. The splash is visible only for a frame because startup is a no-op (user decision). The release-build fallback was checked by widget test only, not on device.

## Plan Change Log

- 2026-12-12, pre-approval review: renamed the Cubit to `LoginCubit` with a sealed submission status (story 1.2 compatibility); added matrix rows for field properties, `AutofillGroup`, Remember me and missing config; `const String.fromEnvironment`; `buildRouter()` built once; fallback screen in its own file; testable crash installer; injected splash startup with `mounted` check; scrollable login and phone-size scale test; `GradientButton` signature. README work stays with the README story. KEEP: decisions block, Never list.

## Review Triage Log

Pass 1 (quick lens): high 0, medium 1, low 8, false 3, maybe-false 0, plus 1 deferred doc fix.

| # | Finding | Verdict | Route | Evidence / action |
|---|---------|---------|-------|-------------------|
| 1 | `material_ui` kept, against story AC and spine Stack note | false (code) | defer (docs) | User reversed the removal after the build; frozen decisions and AC amended. Spine Stack note and memlog need a docs fix, deferred. |
| 2 | Field edits keep `submission` at `LoginSubmitted` | medium | patch | `copyWith` in `emailChanged`/`passwordChanged` leaves `submission` untouched; re-submit emits an equal state. Reset to `LoginIdle` on edit. |
| 3 | `visiblePassword` keyboard type on an obscured field | low | patch | Android embedding maps it to the visible-password variation before checking `obscureText`. Remove the line. |
| 4 | `ColorScheme` repeats danger and inkMuted hex | low | patch | Reference `AppColors.light`. Gradient endpoints in `AppColors.light` are the token source, not a copy: rejected. |
| 5 | Raw sizes (240, 24) and 32 side margin vs DESIGN 16 | low | reject | Sizes are asset dimensions, not spacing tokens. The 32 inset follows the Figma login frame; cosmetic. Raised to the user. |
| 6 | Fallback and config screens hard-code colors and type | low | reject | Deliberate: they render when the theme or config may be broken, documented in their doc comments. |
| 7 | splash and router import each other | low | patch | Move `AppRoutes` to `lib/app/app_routes.dart`. |
| 8 | Splash library doc claims views read `LoginCubit` | low | patch | Reword. |
| 9 | `AppRadii`/`AppSpacing` share the theme file | low | patch | Spine: one public class per file. Move each to its own file. |
| 10 | Crash test sets `ErrorWidget.builder` by hand | low | patch | Test never exercises `installCrashHandlers` or the log. Use the installer with a capturing logger. |
| 11 | Splash launch test checks only the end state | low | patch | Assert `SplashScreen` after the first pump. |
| 12 | Binary assets missing from the diff | false | reject | The staged diff was limited to code paths; the assets exist on disk and will be committed. |
| 13 | `AppColors.copyWith` lacks a doc comment | low | patch | Add one. |

## Design Notes

- Live validation: `LoginCubit` stores `submitAttempted`; errors are computed only when it is true, so typing before the first submit shows nothing. The view passes `errorText` from state to each `TextField` rather than using `Form` validators, which keeps rules out of the widget.
- The view keeps `TextEditingController`s and `FocusNode`s (UI plumbing) and forwards `onChanged` to the Cubit. In RN terms, the Cubit is a Zustand store holding `{email, password, obscure, rememberMe, submitAttempted}`.
- Splash startup work is a `Future<void> Function()` constructor parameter, default a no-op. The splash awaits it, checks `mounted`, then `context.go(AppRoutes.login)`. Story 1.3 passes session restore instead.
- Login body is a `SingleChildScrollView` so it survives the keyboard and text scale 1.3.
- `GradientButton({required VoidCallback? onPressed, required Widget child})`: null `onPressed` disables it, `child` lets 1.2 show a spinner. It is a `DecoratedBox` with the `AppColors.brandGradient` and `buttonShadow`, wrapping an `InkWell` 48dp tall (44 drawn, raised to meet the tap floor).

## Verification

**Commands:**
- `flutter analyze` -- expected: No issues found
- `flutter test` -- expected: all tests pass
- `git check-ignore config/dev.json` -- expected: prints the path

**Manual checks (if no CLI):**
- `flutter run --dart-define-from-file=config/dev.json` on the Pixel_10_Pro emulator: splash with brand, then login; empty submit shows both errors. Screenshot.
- Release build with a temporary throwing widget shows the fallback screen (remove the widget after).
- Emulator font scale 1.3: no overflow stripes on login.
