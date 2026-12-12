---
type: epic
title: "Merchants sign in"
parent: "initiative-order-shipping-insights"
okrs: [OKR-1]
sources:
  - _bmad-output/initiative-order-shipping-insights/initiative-order-shipping-insights.md
companions:
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md
  - _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md
covers: [E01, E01-REQ-01, E01-REQ-02, E01-REQ-03, E01-REQ-04, REQ-01]
invariants: [INV-1, INV-2, INV-3, INV-4, INV-5]
after: []
refined: true
risk: high
---

# Merchants sign in

## Description

A merchant opens the app on a branded splash, signs in with email and password against the Postman mock, and keeps or ends the session cleanly ([initiative](../../initiative-order-shipping-insights.md), capability E01). This epic also lays the foundation every later epic builds on: the app shell, theme, router, ApiClient, the Result and AppFailure core, the crash safety net, and Firebase setup.

## Outcome

A merchant goes from launch to a signed-in dashboard, or sees why sign-in failed, on the Android emulator.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | Required features demoable end to end | 0 of 5 capabilities | All of E01–E05 run on the Android emulator against the mock backend | Passable, plus unit tests on critical logic pass and the README meets REQ-02 to REQ-04 | Good, plus the app builds and runs on the iOS simulator | Live run-through on the Android emulator before submission | S1, S2, S3 |

## Invariants

- **INV-1, Flutter:** The app shall be built with Flutter.
- **INV-2, Figma:** Each screen shall follow the Figma design's layout, colors and components.
- **INV-3, Layering:** Business logic shall live outside UI widgets, in a BLoC, MVC or MVVM layer.
- **INV-4, Failures:** IF an operation fails, THEN the app shall show a user-facing error message instead of crashing.
- **INV-5, Secrets:** The repository shall contain no API keys, Firebase service credentials or private keys.

## Requirements

- **E01-REQ-01:** When the app launches, the app shall show a loading page that displays the merchant logo.
- **E01-REQ-02:** The login screen shall accept a merchant's email and password.
- **E01-REQ-03:** When a merchant submits valid credentials, the app shall open the dashboard.
- **E01-REQ-04:** IF login fails, THEN the app shall show an error message that states the cause.
- **REQ-01:** The app shall read its data from a Postman Mock Server or an equivalent simulated backend.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **S1** | Splash and login screen on the app shell, theme, router, config and crash net | E01-REQ-01, E01-REQ-02 | INV-1, INV-2, INV-3, INV-4, INV-5 | OKR-1 |
| **S2** | Mock login through ApiClient and Result into the signed-in drawer shell | E01-REQ-03, E01-REQ-04, REQ-01 | INV-3, INV-4, INV-5 | OKR-1 |
| **S3** | Firebase setup, anonymous identity, Remember me, logout and 401 handling | E01-REQ-01, E01-REQ-03, E01-REQ-04 | INV-4, INV-5 | OKR-1 |

## Done when

- On the Android emulator, the splash shows the brand-slot logo, then Login or the dashboard (E01-REQ-01, OKR-1).
- The demo credentials open the dashboard, and the mock's failing-login example shows "Wrong email or password." (E01-REQ-03, E01-REQ-04).
- `flutter test` passes with `bloc_test` coverage of `SessionCubit` and plain tests of `failureMessage` (OKR-1 Good).
- `git status` after `flutterfire configure` shows no Firebase client config, and a secret scan finds nothing (INV-5).
- Every public class, method and widget in this epic's code carries a `///` doc comment, and each feature's main file opens with a library doc comment (spine Consistency conventions, Comments; the brief asks to thoroughly comment the code).

## Boundaries

- Non-goal: a real authentication service; login checks credentials against the mock.
- Non-goal: the forgot password dialog (stretch); the link stays hidden.
- Touch point: notifications list and cached dashboard keys in `shared_preferences`; logout clears them; owner: epic-status-push and epic-dashboard.

## References

- parent: _bmad-output/initiative-order-shipping-insights/initiative-order-shipping-insights.md, sections Capabilities and Requirements
- design: _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md
- design: _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#key-flows
- architecture: _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md (AD-1, AD-2, AD-3, AD-5, AD-10, AD-12)

## Notes

- Decision: 2026-12-12, user chose. No per-epic UX or architecture run; stories cite the initiative System UX (DESIGN.md, EXPERIENCE.md) and the architecture spine AD-n directly.
- Decision: 2026-12-12, user chose. Every story is detailed now as a Refined Story, so any story can be built without coming back.
