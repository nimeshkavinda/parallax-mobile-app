---
type: initiative
title: "Merchants see their customers' order shipping progress in a Flutter app"
okrs: [OKR-1]
sources:
  - _bmad-output/notes/2026-12-11-parallax-selection-test-brief.md
companions:
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/ux-system-order-shipping-insights.md
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md
  - _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md
risk: high
---

# Merchants see their customers' order shipping progress in a Flutter app

## Description

Parallax's selection test asks for a Flutter app that gives merchants insight into the shipping progress of their customers' orders, built to the Figma design against a simulated backend ([brief note](../notes/2026-12-11-parallax-selection-test-brief.md)). When this initiative completes, every required feature runs in a demo and the public repository is submitted with its README.

## Outcome

A merchant signs in, sees order, finance and status statistics, works with orders by status, and follows an order's transport and status changes, demoed by 2026-12-14.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Children |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | Required features demoable end to end | 0 of 5 capabilities | All of E01–E05 run on the Android emulator against the mock backend | Passable, plus unit tests on critical logic pass and the README meets REQ-02 to REQ-04 | Good, plus the app builds and runs on the iOS simulator | Live run-through on the Android emulator before submission | E01, E02, E03, E04, E05 |

## Capabilities

| ID | Capability / Workstream | Owning Children | OKRs Moved |
| --- | --- | --- | --- |
| E01 | Sign-in: loading page with merchant logo, then email and password login | epic sign-in | OKR-1 |
| E02 | Dashboard: order, finance and status statistics widgets | epic dashboard | OKR-1 |
| E03 | Orders: list by status, Excel download, view and add remarks | epic orders | OKR-1 |
| E04 | Order tracking: show an order's transport route on a map | epic tracking | OKR-1 |
| E05 | Status push: push notification when an order's status changes | epic status push | OKR-1 |

## Requirements

- **E01-REQ-01:** When the app launches, the app shall show a loading page that displays the merchant logo.
- **E01-REQ-02:** The login screen shall accept a merchant's email and password.
- **E01-REQ-03:** When a merchant submits valid credentials, the app shall open the dashboard.
- **E01-REQ-04:** IF login fails, THEN the app shall show an error message that states the cause.
- **E02-REQ-01:** The dashboard shall show an order statistics widget.
- **E02-REQ-02:** The dashboard shall show a finance statistics widget.
- **E02-REQ-03:** The dashboard shall show a status statistics widget.
- **E03-REQ-01:** The orders section shall list orders separately for each order status.
- **E03-REQ-02:** When the merchant requests a download, the app shall export orders as an Excel file.
- **E03-REQ-03:** The app shall show the remarks added to an order.
- **E03-REQ-04:** When the merchant submits a remark, the app shall add it to that order's remarks.
- **E04-REQ-01:** The app shall show an order's transport route on a map.
- **E05-REQ-01:** When an order's status changes, the app shall receive a Firebase push notification naming the new status.
- **E05-REQ-02:** The backend shall expose an API call that changes an order's status.
- **REQ-01:** The app shall read its data from a Postman Mock Server or an equivalent simulated backend.
- **REQ-02:** The README shall document app setup and mock server configuration, and link the mock server.
- **REQ-03:** The README shall describe the implementation approach and the challenges faced.
- **REQ-04:** The README shall list covered and uncovered requirements separately.
- **REQ-05:** The source code shall be published in a public GitHub repository.

## Invariants

- **INV-1 — Flutter:** The app shall be built with Flutter.
- **INV-2 — Figma:** Each screen shall follow the Figma design's layout, colors and components.
- **INV-3 — Layering:** Business logic shall live outside UI widgets, in a BLoC, MVC or MVVM layer.
- **INV-4 — Failures:** IF an operation fails, THEN the app shall show a user-facing error message instead of crashing.
- **INV-5 — Secrets:** The repository shall contain no API keys, Firebase service credentials or private keys.

## Done when

- Each E01–E05 requirement is shown working on the Android emulator against the mock backend (OKR-1 Passable).
- An E05-REQ-02 status change made from Postman produces a push notification on the emulator.
- `flutter test` passes, with unit tests covering the state logic of each epic (OKR-1 Good).
- The README meets REQ-02, REQ-03 and REQ-04, and a secret scan of the repository finds nothing (INV-5).
- The public repository link is emailed to hr@parallax.lk by end of day 2026-12-14 +0530 (REQ-05).

## Boundaries

- Non-goal: a real authentication service. Login checks credentials against the simulated backend.
- Non-goal: Figma screens the brief does not require: forgot password dialog, Invoice History tab, Order History tab. Stretch only, after E01–E05.
- Non-goal: iOS push notifications. iOS must build, but push is demoed on Android.
- Non-goal: live GPS tracking. The route illustrates transport from backend data.

## References

- brief — _bmad-output/notes/2026-12-11-parallax-selection-test-brief.md, sections Key points and Asks and obligations
- raw — _bmad-output/raw/2026-12-11-parallax-selection-test-brief.txt
- ux — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/ux-system-order-shipping-insights.md, with DESIGN.md and EXPERIENCE.md beside it
- architecture — _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md, AD-1 to AD-12 and Cut order
- tickets — _bmad-output/initiative-order-shipping-insights/tickets/tickets.toml, five epics in build order
- design — Figma "Assignment-for-App-Candidate", linked in the brief; frames Login 12, Dashboard 4, Dashboard 6, Merchant Orders 3 and 8, View Order Details 5–7

## Notes

- Decision: 2026-12-11, user delegated scope picks. Figma extras (forgot password, Invoice History, Order History tabs) are out, kept as stretch.
- Decision: 2026-12-11, user delegated. The approach-and-challenges brief is a README section.
- Decision: 2026-12-11, user delegated. Android is the demo platform; iOS push is out because it needs a paid Apple account.
- Decision: 2026-12-11, user delegated. The deadline is end of day Monday 2026-12-14, +0530.
- Assumption: The brief's code-quality suggestions are treated as binding, since reviewers grade them (INV-3, INV-4, unit tests).
- Assumption: The map route uses simulated coordinates from the mock backend.
- Decision: 2026-12-12, user chose. The Excel file is built on the device, saved to Downloads, then uploaded to Cloud Storage with a Firestore metadata document. See [architecture spine](arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md) AD-9.
- Decision: 2026-12-12, user chose. Postman calls the `updateOrderStatus` Cloud Function (Blaze plan), which writes Firestore; a Firestore trigger sends the FCM push to the merchant's topic. The Postman mock serves all reads, with Firestore overlaying live status and added remarks. See [architecture spine](arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md) AD-3 to AD-7.
- Decision: 2026-12-11, user chose. The merchant logo is a brand slot (one configurable logo and name, filled with a neutral demo wordmark), and the "Powered by curfox.lk" footer stays as text. Dashboard widgets use Material 3 plus `fl_chart` for the status ratio ring; Winston may revisit the library. See [System UX](ux-system-order-shipping-insights/ux-system-order-shipping-insights.md).
- Decision: 2026-12-12, user chose. Five epics sliced into 15 stories: E01 three (foundation first: shell, theme, router, crash net, then ApiClient and Result, then Firebase and session), E02 two, E03 five, E04 one, E05 four. The README and pre-ship gate story is the last E05 story. No per-epic UX or architecture runs. Every story detailed now.
- Decision: 2026-12-12, Sofia's slicing call. Cut-order stories: 3.3 Storage upload (cut 1), 3.5 Firestore remarks (cut 4), 5.3 notifications list (cut 3); cut 2, live tile counts, is one marked criterion in 3.1.
