---
id: 1
type: story
title: "Merchant reads order, finance and status statistics"
parent: epic-dashboard
covers: [E02-REQ-01, E02-REQ-02, E02-REQ-03]
okrs: [OKR-1]
invariants: [INV-2, INV-3, INV-4]
context: [_bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md, _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md]
after: ['1.3']
refined: true
hitl: false
risk: medium
---

# Merchant reads order, finance and status statistics

## Description

The dashboard replaces story 1.2's placeholder with the Orders, Finance Statistics and Status Statistics cards, filled from the mock. Loading, error, refresh and an offline cache follow EXPERIENCE State Patterns.

## Requirements

- **E02-REQ-01 — Mock data:** The collection shall hold a dashboard example whose numbers match Dashboard 4.
- **E02-REQ-01 — Orders card:** The dashboard shall show the Orders stat card with Orders Count and Total Delivery Charge.
- **E02-REQ-02 — Finance card:** The dashboard shall show the Finance Statistics stat card with Invoice value, Pending Invoice, Paid Invoice value and Approved Invoice.
- **E02-REQ-03 — Status card:** The dashboard shall show the Status Statistics summary card with its icon, title and a "show details" link.
- **E02-REQ-03 — Show details:** WHEN the merchant taps "show details", the router shall open `/dashboard/status`.
- **E02-REQ-03 — Placeholder route:** The `/dashboard/status` route shall show a placeholder screen until story 2 replaces it.
- **E02-REQ-01 — Short numbers:** The stat cards shall shorten values of 1,000 or more, for example 3.1k and 234.1k.
- **E02-REQ-02 — Money:** The stat cards shall show money in LKR, formatted in the view layer.
- **INV-2 — Flat cards:** The Orders and Finance Statistics cards shall have radius 8 with no shadow.
- **INV-2 — Status card shape:** The Status Statistics card shall have radius 16 with a shadow.
- **INV-2 — Footer:** The dashboard shall show "Powered by curfox.lk" at the bottom of its scrolling content.
- **INV-4 — First load:** WHILE the first load runs, the dashboard shall show skeleton cards in the shape of the real cards.
- **INV-4 — Refresh:** WHEN the merchant pulls to refresh, the dashboard shall keep the current numbers visible until new ones arrive.
- **INV-4 — Load error:** IF the dashboard load fails with no cache, THEN the dashboard shall show "Can't load dashboard." with a Retry button.
- **AD-12 — Cache write:** WHEN a dashboard load succeeds, `DashboardRepository` shall save the numbers as JSON under the cached dashboard key in `LocalStore`.
- **INV-4 — Offline:** IF the dashboard load fails and a cache exists, THEN the dashboard shall show the cached numbers with an "Offline" caption.
- **INV-3 — Route scope:** `DashboardCubit` shall be provided in the `/dashboard` route builder and closed when the route is popped.
- **OKR-1 — Tests:** `flutter test` shall pass with `bloc_test` cases for load success, failure with cache, failure without cache and refresh.

## Invariants & Boundaries

- Binding invariants: `INV-2` (Figma), `INV-3` (Layering), `INV-4` (Failures)
- Must not change: dashboard numbers stay as the mock gives them, never adjusted by Firestore statuses (AD-4).
- Must not change: the bell stays hidden until epic-status-push story 3 adds the Notifications list.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E02-REQ-01 to 03 | Log in against the mock | Three cards with the Dashboard 4 values | Emulator run against the mock |
| Short numbers | Value 234100 | "234.1k" | Unit test of the formatter |
| First load | Slow fake repository | Skeleton cards, then real cards | Widget test |
| Load error | Fake repository returns `Err(network)`, no cache | "Can't load dashboard." and Retry | `bloc_test`; widget test |
| Offline | Cache seeded; fake returns `Err(network)` | Cached numbers with "Offline" caption | `bloc_test` |
| Show details | Tap "show details" | `/dashboard/status` opens | Widget or router test |

Verify: After login on the Android emulator, the three cards fill in with the Dashboard 4 numbers; with airplane mode on, a relaunch shows the same numbers with an "Offline" caption.

## References

- parent — _bmad-output/initiative-order-shipping-insights/tickets/epic-dashboard/epic-dashboard.md, section Requirements
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md, sections Components, Elevation & Depth, Shapes
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#component-patterns
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#state-patterns
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#key-flows
- architecture — _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md (AD-1, AD-2, AD-3, AD-4, AD-12)

## Notes

- Skills: flutter-implement-json-serialization, dart-add-unit-test, flutter-add-widget-test, flutter-fix-layout-issues, dart-run-static-analysis. Run `dart-run-static-analysis` before the PR.
- Spine wins over skill: `flutter-implement-json-serialization` leans on freezed or code generation; this project uses hand-written `fromJson` and `toJson` (spine conventions table).
