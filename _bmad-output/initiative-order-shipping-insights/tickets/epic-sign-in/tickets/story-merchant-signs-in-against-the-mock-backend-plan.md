---
title: 'Merchant signs in against the mock backend'
type: feature
ticket: '2'
created: '2026-12-12'
status: built
baseline_revision: '1041d71c11b88941d6492be4801c6d8c28827be6'
route: full
route_source: auto
risk: high
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md
  - _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md
  - _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-4-cubit-layering.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** E01-REQ-03, E01-REQ-04, REQ-01, INV-3, INV-4, INV-5, OKR-1

**Problem:** Log In only validates locally. There is no HTTP client, no failure model, no session and no signed-in screen, so a merchant cannot reach the dashboard or learn why sign-in failed.

**Approach:** Add the `Result`/`AppFailure` core with one `failureMessage`, a Dio `ApiClient`, an `AuthRepository` that logs in against the Postman mock, a global `SessionCubit` that drives the `go_router` guard, and a shell route with a drawer over two placeholder screens. Commit the Postman collection with a success and a body-matched 401 example.

**Decisions (user, 2026-12-12):**
- `failureMessage` copy. network: "Can't reach the server. Check your connection and try again." unauthorized: "Wrong email or password." storage: "Couldn't save the file." permission: "The app doesn't have permission to do that." With `thing`, server, notFound and unknown return "Can't load {thing}.". Without `thing`: server "Something went wrong on our side. Try again in a moment.", notFound "We couldn't find that.", unknown "Something went wrong. Try again."
- unauthorized stays one case. The session-expired copy is the next story's own logout reason, outside `failureMessage`.
- Mock contract: `POST /auth/login` with JSON `{email, password}`. Demo `nadeesha@iphonestore.lk` / `demo1234`. Failing example: same email, password `wrong-password`, 401 with `{"error":{"code":"invalid_credentials","message":"Wrong email or password."}}`. Success: `{"token": "...", "merchant": {"id":"MC-0002","name":"Iphone Store","email":"nadeesha@iphonestore.lk"}}`.
- Body matching: the app sends `x-mock-match-request-body: true` on the login request. Postman docs: the header turns body matching on per request and beats the server setting; examples need the same `Content-Type`. Behavior when no example body matches is undocumented, so the demo uses the exact example passwords.

## Boundaries & Constraints

**Always:** INV-3: `LoginCubit` and `SessionCubit` call only `AuthRepository`; views call only Cubits and never import Dio. INV-4: every public repository method returns `Future<Result<T>>` and never throws; `AppFailure` is sealed with network, unauthorized, notFound, server, storage, permission, unknown; copy only in `failureMessage`. INV-5: collection holds no keys; base URL stays in gitignored `config/dev.json`. `SessionCubit` provided once above `MaterialApp.router`; `AuthRepository` via root `RepositoryProvider`. `///` on every public API; `material_ui` imports; theme values only.

**Never:** No Remember me persistence, Firebase or 401 interceptor (story 1.3). No session restore on splash. No dashboard or orders data (their epics). No change to story 1.1's validation copy or keyboard behavior. No `ChangeNotifier`, `get_it`, code generation or mockito.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| E01-REQ-03 | Success | Demo credentials | Spinner in the button, taps ignored, then `/dashboard` placeholder inside the drawer shell | No error expected |
| E01-REQ-03 | Bearer | After success, any mock request | `Authorization: Bearer <token>` header | No error expected |
| E01-REQ-04 | 401 | Demo email, wrong password | "Wrong email or password." under the fields; email kept; button active | Repository returns `Err(UnauthorizedFailure)` |
| E01-REQ-04 | Offline | Connection error or timeout | "Can't reach the server. Check your connection and try again."; button active | `Err(NetworkFailure)` |
| E01-REQ-04 | 5xx | Mock returns 500 | Server copy from `failureMessage` | `Err(ServerFailure)` |
| E01-REQ-04 | Bad body | 200 with unparseable JSON | Unknown copy | `Err(UnknownFailure)` |
| E01-REQ-03 | Guard | `/dashboard` with no session | `/login` | No error expected |
| E01-REQ-03 | Logout | Tap Log out in the drawer | Session cleared, token dropped, `/login` | No error expected |
| E01-REQ-03 | Drawer | Tap hamburger | Brand slot, "Iphone Store", Dashboard, My Orders, Log out | No error expected |
| REQ-01 | Collection | Import `postman/` | Both login examples listed; mock serves each | n/a |

</frozen-after-approval>

## Code Map

- `lib/app/app.dart` -- `ParallaxApp` builds router once in `initState`. Extend: build `ApiClient`, `AuthRepository`, `SessionCubit` there; wrap in `RepositoryProvider<AuthRepository>`, `BlocProvider<SessionCubit>.value`, and a `BlocListener<SessionCubit>` that calls `_router.refresh()` (exists in go_router 18, `router.dart:600`). Close the Cubit in `dispose`.
- `lib/app/router.dart` -- `buildRouter()` → `buildRouter({required SessionCubit session})` with `redirect` and a `ShellRoute`. Keep `errorBuilder`.
- `lib/app/app_routes.dart` -- add `dashboard`, `orders`.
- `lib/features/auth/cubit/login_cubit.dart`, `login_state.dart` -- `LoginSubmitted` is the placeholder to replace. Keep validators, `submitAttempted`, field-edit reset.
- `lib/features/auth/view/login_screen.dart` -- `_submit` and `GradientButton(onPressed:, child:)` already support null and a spinner child.
- `lib/core/widgets/brand_slot.dart` -- reuse in the drawer.
- Tests touching `LoginCubit()` and `buildRouter()`: `test/features/auth/cubit/login_cubit_test.dart`, `test/features/auth/view/login_screen_test.dart`, `test/app/router_test.dart`.

## Tasks & Acceptance

**Execution:**
- [x] `pubspec.yaml` -- add `dio ^5.11.1`; dev `mocktail ^1.0.5`.
- [x] `postman/parallax-mock.postman_collection.json`, `postman/README.md` -- v2.1 collection, request "Log in" with both examples (compact JSON bodies byte-identical to what Dio sends, `Content-Type: application/json` on request and examples); README gives import and mock steps and the body-matching mechanism with its doc link.
- [x] `lib/core/result/result.dart` -- sealed `Result<T>`: `Ok<T>(value)`, `Err<T>(failure)`.
- [x] `lib/core/errors/app_failure.dart`, `failure_message.dart` -- sealed failure, seven `final` subclasses; `failureMessage(AppFailure, {String? thing})` as decided.
- [x] `lib/core/network/api_client.dart`, `dio_failure.dart` -- one Dio with base URL and 15s timeouts; `setToken(String?)` drives a bearer interceptor; `post`. `failureFromDio(DioException)` maps types and status codes.
- [x] `lib/features/auth/data/merchant.dart`, `auth_session.dart`, `auth_repository.dart` -- hand-written `fromJson`/`toJson` with pattern matching; `login` and `logout` return `Result`, set and clear the token.
- [x] `lib/features/auth/cubit/session_cubit.dart`, `session_state.dart` -- sealed `SessionSignedOut | SessionSignedIn(merchant)`; `signedIn(AuthSession)`, `logout()`.
- [x] `lib/features/auth/cubit/login_cubit.dart`, `login_state.dart` -- inject `AuthRepository`; submission `Idle | Submitting | Succeeded(session) | Failed(failure)`; ignore submit while submitting; field edits keep `Submitting`.
- [x] `lib/features/auth/view/login_screen.dart` -- spinner while submitting, `onPressed: null`; form error under the fields; `BlocListener` passes success to `SessionCubit.signedIn`.
- [x] `lib/app/shell/signed_in_shell.dart`, `app_drawer.dart` -- Scaffold, app bar title from location, hamburger with tooltip "Open menu", drawer items.
- [x] `lib/features/dashboard/view/dashboard_placeholder.dart`, `lib/features/orders/view/orders_placeholder.dart` -- centered title.
- [x] `lib/app/router.dart`, `app_routes.dart`, `app.dart` -- guard, shell, providers.
- [x] `test/` -- `failureMessage` every case with and without `thing`; `failureFromDio`; `Merchant`/`AuthSession` JSON round trip and bad shape; `AuthRepository` with a fake `HttpClientAdapter` (200 then bearer on next request, header sent, 401, 500, connection error, bad body); `bloc_test` for `LoginCubit` (success, 401, network, server, double submit) and `SessionCubit`; router guard and logout; login widget tests for spinner, error copy, email kept, button re-enabled; shell test for drawer items, hamburger label, Log out.

**Acceptance Criteria:**
- REQ-01: `ApiClient` shall send every mock request through one Dio instance whose base URL is `MOCK_BASE_URL`.
- E01-REQ-03: WHEN the session is cleared, the router shall open `/login`.
- E01-REQ-03: The hamburger button shall carry a semantic label.
- OKR-1: `flutter analyze --fatal-infos` shall report no issues, and `flutter test` shall pass.
- OKR-1: WHEN the demo credentials and the wrong password are each submitted on the Android emulator against the real mock, the app shall show the dashboard placeholder and the 401 copy respectively.

## Implementation Notes

## Plan Change Log

## Review Triage Log

| Finding | Verdict and evidence | Resolution |
| --- | --- | --- |
| Android networking | High. Only debug and profile manifests requested internet access. | Added the permission to the main manifest and checked the merged release manifest. |
| Malformed HTTP error body | Medium. Tests reproduced an unknown error for both 401 and 500 when Dio tried to decode invalid JSON. | Skip error body decoding. Both tests now report the correct failure. |
| Invalid mock URL | Medium. A bare hostname passed config validation and lacked the host component Dio requires. | Check scheme and host before constructing the client. The configuration screen identifies invalid values. |
| Route prefix | Low. A router test showed that a signed-out visit to `/orders-invalid` skipped the fallback. | Match the registered paths exactly. |
| Blank token | Medium. A whitespace token produced a successful login. | Reject blank tokens during parsing. A test checks that the next request has no bearer. |
| Live mock evidence | False as a remaining gap. The review diff did not contain the manual run results. | Recorded both responses and the emulator checks below. |

## Design Notes

- Success flow: `LoginCubit` emits `LoginSucceeded(session)`; the login view's `BlocListener` calls `SessionCubit.signedIn(session)`; the app's `BlocListener` calls `router.refresh()`; `redirect` sends `/login` to `/dashboard`. No Cubit holds another Cubit, and no `ChangeNotifier` is needed for `refreshListenable`.
- `redirect`: signed out on `/dashboard` or `/orders` → `/login`; signed in on `/login` → `/dashboard`; else null. `/splash` is left alone.
- `failureFromDio`: connection/send/receive timeout and connectionError → network; badResponse 401 → unauthorized, 403 → permission, 404 → notFound, ≥500 → server; else unknown. Parsing errors (`FormatException`, `TypeError`) → unknown.
- `failureFromDio` sits in `core/network` so later repositories reuse one mapping instead of repeating it.

## Verification

**Commands:**
- `flutter analyze --fatal-infos` -- expected: No issues found
- `flutter test` -- expected: all pass
- `git status --short config/` -- expected: `config/dev.json` not listed

**Manual checks (if no CLI):**
- Pixel_10_Pro, `flutter run --dart-define-from-file=config/dev.json` against the real mock: demo credentials open the dashboard with the drawer; wrong password shows the 401 copy with the email kept. Screenshots of both.
- Postman: both examples listed under "Log in"; each returns its status from the mock.

### Results on 2026-12-12

- Flutter analysis with fatal infos reported no issues. All 110 tests passed, including five regression cases that failed before the review fixes.
- Git ignored the local config. The collection contains two saved examples. Replaying their exact request bodies with the matching header returned 200 and 401, with JSON equal to each saved response.
- On Pixel_10_Pro with the local config, `wrong-password` showed "Wrong email or password." under the fields and kept the email. The demo password showed the spinner and opened Dashboard. The drawer showed the brand, Iphone Store, Dashboard, My Orders and Log out.
- In airplane mode the connection message appeared and Log In was active. Restored connectivity, opened My Orders, then logged out and saw an empty login form.
- A password that did not match either example returned 404 in this run. Use the saved examples for the demo.
- The default release build stopped during font subsetting with exit code -9. The retry with `--no-tree-shake-icons` built the APK. Android aapt confirmed `android.permission.INTERNET` in the APK. The emulator checks used the debug build.
