---
id: 1
type: story
title: "Merchant reaches the login screen from a branded splash"
parent: epic-sign-in
covers: [E01-REQ-01, E01-REQ-02]
okrs: [OKR-1]
invariants: [INV-1, INV-2, INV-3, INV-4, INV-5]
context: [_bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md, _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md]
after: []
refined: true
hitl: false
risk: medium
---

# Merchant reaches the login screen from a branded splash

## Description

The app launches on the brand-slot splash and opens a themed login screen whose fields validate and autofill. This first story also lays the app shell every later story builds on: theme, router, config file and crash safety net.

## Requirements

- **E01-REQ-01 — Splash logo:** WHEN the app launches, the app shall show the splash screen with the brand-slot logo and the configured `MERCHANT_BRAND_NAME`.
- **E01-REQ-01 — Splash exit:** WHEN the splash finishes its startup work, the router shall open the login screen.
- **E01-REQ-02 — Fields:** The login screen shall show an email field, a password field, a Remember me checkbox and a Log In button.
- **E01-REQ-02 — Email keyboard:** The email field shall use the email keyboard type and the email autofill hint.
- **E01-REQ-02 — Password field:** The password field shall obscure its text and use the password autofill hint.
- **E01-REQ-02 — Eye toggle:** WHEN the merchant taps the eye icon, the password field shall switch between obscured and visible text.
- **E01-REQ-02 — Autofill group:** The login form shall wrap the email and password fields in one `AutofillGroup`.
- **E01-REQ-02 — Next action:** WHEN the merchant presses the keyboard's next action in the email field, the login form shall move focus to the password field.
- **E01-REQ-02 — Done action:** WHEN the merchant presses the keyboard's done action in the password field, the login form shall submit.
- **E01-REQ-02 — Empty email:** IF the email is empty on submit, THEN the login form shall show "Enter your email." under the email field.
- **E01-REQ-02 — Bad email:** IF the email is not a valid address on submit, THEN the login form shall show "Enter a valid email." under the email field.
- **E01-REQ-02 — Empty password:** IF the password is empty on submit, THEN the login form shall show "Enter your password." under the password field.
- **E01-REQ-02 — Live validation:** WHEN a submit has failed validation, the login form shall re-validate each field as the merchant types.
- **E01-REQ-02 — Forgot password hidden:** The login screen shall not show a "Forgot password?" link.
- **INV-3 — Validation layer:** The login form's validation rules shall live in a Cubit or plain Dart class, not in the widget.
- **INV-2 — Theme:** The app shall take every color, text style and radius from one `ThemeData` and `ThemeExtension` built from DESIGN.md tokens.
- **INV-2 — Inter:** The app shall render text in Inter from font files bundled as assets.
- **INV-2 — Footer:** The splash and login screens shall show the text "Powered by curfox.lk".
- **INV-4 — Framework errors:** IF a Flutter framework error occurs, THEN `FlutterError.onError` shall log it.
- **INV-4 — Async errors:** IF an uncaught asynchronous error occurs, THEN `PlatformDispatcher.instance.onError` shall log it and report it handled.
- **INV-4 — Fallback screen:** IF a widget fails to build in a release build, THEN `ErrorWidget.builder` shall show a plain fallback screen, never the red error screen.
- **INV-5 — Config file:** The app shall read `MOCK_BASE_URL` and `MERCHANT_BRAND_NAME` only from a file passed with `--dart-define-from-file`.
- **INV-5 — Config ignored:** The repository shall ignore `config/dev.json` and commit `config/dev.example.json` with placeholder values.
- **AD-1 — Router:** The app shall route with `go_router`, with `/splash` as the initial location and `/login` as a route.
- **AD-1 — No material_ui:** `pubspec.yaml` shall not list the `material_ui` package.
- **Accessibility — Labels:** The eye icon button shall carry a semantic label.
- **Accessibility — Targets:** Every tappable control on the login screen shall have a tap target of at least 48dp.
- **Accessibility — Text scale:** The login screen shall render at a system text scale of 1.3 without overflow.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Flutter), `INV-2` (Figma), `INV-3` (Layering), `INV-4` (Failures), `INV-5` (Secrets)
- Must not change: a valid submit makes no network call in this story. Story 2 wires submit to the mock.
- Must not change: no hex color values in widgets (DESIGN Do's and Don'ts).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E01-REQ-01 | Cold launch with `config/dev.json` naming a brand | Splash shows the wordmark and name, then Login | Emulator run |
| E01-REQ-02 empty | Tap Log In with both fields empty | "Enter your email." and "Enter your password." under the fields | Widget test |
| E01-REQ-02 bad email | Email `nadeesha@`, then submit | "Enter a valid email." | Widget test |
| E01-REQ-02 keyboard | Next in email, done in password | Focus moves; done triggers submit | Widget test |
| E01-REQ-02 eye | Tap the eye icon twice | Text visible, then obscured | Widget test |
| INV-4 | A test widget that throws during build, in release mode | Fallback screen, no red screen | Emulator run of a release build |
| INV-5 | `git status` after creating `config/dev.json` | File not listed | CLI |
| Accessibility | Text scale 1.3 on the emulator | No overflow stripes on Login | Emulator run |

Verify: On the Android emulator, the app opens on the splash with the demo wordmark, then Login; tapping Log In with empty fields shows the validation copy under each field.

## References

- parent — _bmad-output/initiative-order-shipping-insights/tickets/epic-sign-in/epic-sign-in.md, section Requirements
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md, sections Brand & Style, Typography, Components
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#component-patterns
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#voice-and-tone
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#accessibility-floor
- architecture — _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md (AD-1, AD-2, AD-10, section Consistency conventions)

## Notes

- Decision: 2026-12-12, agreed with the user before slicing. Login uses `AutofillGroup` with the email and password autofill hints, keyboard actions next then done, and submit on done.
- Decision: 2026-12-12, user chose (memlog). `material_ui` is removed; Material 3 ships with Flutter.
- Skills: flutter-apply-architecture-best-practices, flutter-setup-declarative-routing, dart-add-unit-test, flutter-add-widget-test, flutter-fix-layout-issues, dart-run-static-analysis. Run `dart-run-static-analysis` before the PR.
- Spine wins over skill: `flutter-apply-architecture-best-practices` has ViewModels extend `ChangeNotifier`; this project uses Cubits from `flutter_bloc` (AD-1, DR-4).
- Spine wins over skill: `flutter-apply-architecture-best-practices` groups `data/` and `domain/` folders by type; this project uses feature-first `lib/features/<feature>/{data,cubit,view}` (spine conventions table).
- Spine wins over skill: `flutter-apply-architecture-best-practices` leans on freezed or code generation; this project uses hand-written `fromJson` and `toJson` (spine conventions table).
