---
id: 2
type: story
title: "Merchant signs in against the mock backend"
parent: epic-sign-in
covers: [E01-REQ-03, E01-REQ-04, REQ-01]
okrs: [OKR-1]
invariants: [INV-3, INV-4, INV-5]
context: [_bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-4-cubit-layering.md]
after: [1]
refined: true
hitl: true
risk: high
---

# Merchant signs in against the mock backend

## Description

A merchant's credentials go to the Postman mock through one `ApiClient`, and success opens the signed-in shell with its drawer. This story adds the `Result` and `AppFailure` core every repository returns, and the one `failureMessage` map. A person creates the Postman mock server from the committed collection.

## Requirements

- **REQ-01 — One client:** `ApiClient` shall send every mock request through one Dio instance whose base URL is `MOCK_BASE_URL`.
- **REQ-01 — Collection:** The repository shall hold `postman/parallax-mock.postman_collection.json` with a login example that returns a token and the merchant profile.
- **E01-REQ-04 — Failing example:** The collection shall hold a login example, matched on the request body, that returns 401 with an error body for a wrong password.
- **E01-REQ-03 — Busy button:** WHILE the login request runs, the Log In button shall show a spinner in place of its label and ignore taps.
- **E01-REQ-03 — Success:** WHEN the mock returns a successful login, the app shall open `/dashboard`.
- **E01-REQ-03 — Bearer token:** WHEN login succeeds, `ApiClient` shall add `Authorization: Bearer <token>` to every later mock request.
- **E01-REQ-03 — Drawer shell:** The signed-in routes shall sit in one `go_router` shell route whose app bar hamburger opens a `Drawer`.
- **E01-REQ-03 — Drawer items:** The drawer shall show the brand slot, the merchant name, Dashboard, My Orders and Log out.
- **Accessibility — Hamburger label:** The hamburger button shall carry a semantic label.
- **E01-REQ-03 — Placeholders:** The `/dashboard` and `/orders` routes shall show placeholder screens until their own stories replace them.
- **E01-REQ-03 — Guard:** WHILE no session exists, the router shall redirect any signed-in route to `/login`.
- **E01-REQ-03 — Log out:** WHEN the merchant taps Log out, `SessionCubit` shall clear the in-memory session.
- **E01-REQ-03 — Back to login:** WHEN the session is cleared, the router shall open `/login`.
- **E01-REQ-04 — Wrong credentials:** IF the mock returns 401 for login, THEN the login screen shall show "Wrong email or password." under the fields.
- **E01-REQ-04 — Email kept:** IF login fails, THEN the login form shall keep the entered email.
- **E01-REQ-04 — Offline:** IF the login request cannot connect or times out, THEN the login screen shall show "Can't reach the server. Check your connection and try again."
- **E01-REQ-04 — Server error:** IF the mock returns a 5xx status for login, THEN the login screen shall show the server-error copy from `failureMessage`.
- **E01-REQ-04 — Button re-enabled:** IF login fails, THEN the Log In button shall accept taps again.
- **INV-4 — Result:** Every public repository method shall return `Future<Result<T>>`, with `Ok(value)` or `Err(AppFailure)`.
- **INV-4 — No rethrow:** Each repository shall catch exceptions at the source boundary and return them as an `AppFailure`.
- **INV-4 — Failure cases:** `AppFailure` shall be a sealed class with the cases network, unauthorized, notFound, server, storage, permission and unknown.
- **INV-4 — One copy map:** `failureMessage(AppFailure, {String? thing})` shall return the copy from EXPERIENCE Voice and Tone and State Patterns for each case.
- **INV-3 — Cubit calls:** `LoginCubit` and `SessionCubit` shall call only `AuthRepository`.
- **INV-3 — View calls:** The login and drawer views shall call only Cubits.
- **INV-3 — Global session:** `SessionCubit` shall be provided once above `MaterialApp.router`, and `AuthRepository` through `RepositoryProvider` at the root.
- **OKR-1 — Tests:** `flutter test` shall pass with `bloc_test` cases for `LoginCubit` success, 401, network and server failures.
- **OKR-1 — Copy tests:** `flutter test` shall pass with a plain unit test asserting each `AppFailure` case's `failureMessage` copy.

## Invariants & Boundaries

- Binding invariants: `INV-3` (Layering), `INV-4` (Failures), `INV-5` (Secrets)
- Must not change: story 1's validation copy and keyboard behavior.
- Out of this story: Remember me persistence, Firebase sign-in and the 401 interceptor (story 3).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E01-REQ-03 | Demo credentials from the collection | Spinner, then dashboard placeholder with the drawer | Emulator run against the mock |
| E01-REQ-04 401 | Demo email, wrong password | "Wrong email or password."; email still filled | Emulator run; `bloc_test` |
| E01-REQ-04 network | Airplane mode, valid credentials | Connection copy; button active again | Emulator run; `bloc_test` |
| E01-REQ-04 server | Fake Dio adapter returns 500 | Server-error copy | `bloc_test` |
| Guard | Deep link to `/dashboard` without a session | `/login` opens | Widget or router test |
| `failureMessage` | Each `AppFailure` case | Its EXPERIENCE copy | Unit test |
| REQ-01 | Collection imported into Postman | Both login examples listed; mock serves each | Manual check in Postman |

Verify: With the mock server running, the demo credentials open the dashboard placeholder, and the demo email with a wrong password shows "Wrong email or password." with the email still filled.

## References

- parent — _bmad-output/initiative-order-shipping-insights/tickets/epic-sign-in/epic-sign-in.md, section Requirements
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#key-flows
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#voice-and-tone
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#state-patterns
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#information-architecture
- architecture — _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md (AD-1, AD-2, AD-3, section Contract index)
- architecture — _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-4-cubit-layering.md

## Notes

- Decision: 2026-12-12, agreed with the user before slicing. The mock gets a failing-login example with body matching, so the E01-REQ-04 error can be demoed. Postman's documented mechanism is the `x-mock-match-request-body: true` request header with the saved example's body; confirm it against the Postman mock docs when writing the collection and record the mechanism in the README.
- The person step: import `postman/` into Postman, create the mock server from the collection, and paste its URL into `config/dev.json`.
- High risk: beyond the criteria, run the failing-login example through the real mock server from the emulator, not only a fake Dio adapter.
- Skills: flutter-apply-architecture-best-practices, flutter-implement-json-serialization, flutter-setup-declarative-routing, dart-add-unit-test, flutter-add-widget-test, dart-run-static-analysis. Run `dart-run-static-analysis` before the PR.
- Spine wins over skill: `flutter-apply-architecture-best-practices` has ViewModels extend `ChangeNotifier`; this project uses Cubits from `flutter_bloc` (AD-1, DR-4).
- Spine wins over skill: `flutter-apply-architecture-best-practices` groups `data/` and `domain/` folders by type; this project uses feature-first `lib/features/<feature>/{data,cubit,view}` (spine conventions table).
- Spine wins over skill: `flutter-apply-architecture-best-practices` and `flutter-implement-json-serialization` lean on freezed or code generation; this project uses hand-written `fromJson` and `toJson` (spine conventions table).
