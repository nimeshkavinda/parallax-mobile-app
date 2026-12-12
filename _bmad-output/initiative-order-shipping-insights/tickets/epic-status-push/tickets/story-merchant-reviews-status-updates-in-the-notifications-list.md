---
id: 3
type: story
title: "Merchant reviews status updates in the notifications list"
parent: epic-status-push
covers: [E05-REQ-01]
okrs: [OKR-1]
invariants: [INV-3, INV-4]
context: [_bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md]
after: [2]
refined: true
hitl: false
risk: low
---

# Merchant reviews status updates in the notifications list

## Description

The bell opens a device-stored list of received status pushes, newest first, and each row opens its order. This is cut order 3: dropping it hides the bell, and pushes still arrive and open the order.

## Requirements

- **E05-REQ-01 — Save push:** WHEN `PushService` receives a status push, it shall save it to the notifications list in `LocalStore`, newest first.
- **E05-REQ-01 — Background save:** WHEN a status push arrives while the app is in the background or killed, a background message handler shall save it to the notifications list.
- **E05-REQ-01 — Cap:** The notifications list shall keep at most 50 entries, dropping the oldest.
- **E05-REQ-01 — Bell:** The app bar on every signed-in screen shall show a bell with a semantic label.
- **E05-REQ-01 — Badge:** The bell shall show a badge counting pushes received since the merchant last opened the Notifications list.
- **E05-REQ-01 — Clear badge:** WHEN the merchant opens the Notifications list, `NotificationsCubit` shall reset the badge count to zero.
- **E05-REQ-01 — Open list:** WHEN the merchant taps the bell, the router shall open `/notifications`.
- **E05-REQ-01 — Rows:** The Notifications list shall show each push's message and time, newest first.
- **E05-REQ-01 — Row tap:** WHEN the merchant taps a row, the router shall open that order's detail sheet.
- **INV-4 — Empty:** IF the list is empty, THEN the screen shall show "No status updates yet."
- **INV-3 — Global scope:** `NotificationsCubit` shall be provided once above `MaterialApp.router`.
- **OKR-1 — Tests:** `flutter test` shall pass with `bloc_test` cases for saving, the 50 cap, the badge count and clearing it.

## Invariants & Boundaries

- Binding invariants: `INV-3` (Layering), `INV-4` (Failures)
- Must not change: epic-sign-in story 3's logout already clears this list's key.
- Must not change: story 2's tap routing.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| Save and order | Two pushes, one with the app in the background | Bell badge 2; list shows both, newest first | Emulator run |
| Clear badge | Open the list | Badge gone | Widget test; emulator run |
| Row tap | Tap a row | That order's sheet | Emulator run |
| Cap | 51 saved pushes | 50 kept, oldest dropped | `bloc_test` |
| Empty | Fresh install | "No status updates yet." | Widget test |

Verify: After two Postman status changes, the bell shows a badge of 2, the list shows both newest first, and tapping one opens that order's sheet.

## References

- parent — _bmad-output/initiative-order-shipping-insights/tickets/epic-status-push/epic-status-push.md, section Requirements
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md, section Components (app bar)
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#information-architecture
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#state-patterns
- architecture — _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md (AD-1, AD-8, AD-12, section Cut order)

## Notes

- Decision: 2026-12-12, user chose. Pushes received in the background or while the app is killed are saved through an `onBackgroundMessage` handler, so the list matches what the phone showed.
- Decision: 2026-12-12, user chose. The bell badge counts pushes received since the Notifications list was last opened; opening it clears the badge.
- Decision: 2026-12-12, user confirmed (memlog). The list keeps at most 50 entries.
- Skills: flutter-setup-declarative-routing, dart-add-unit-test, flutter-add-widget-test, dart-run-static-analysis. Run `dart-run-static-analysis` before the PR.
