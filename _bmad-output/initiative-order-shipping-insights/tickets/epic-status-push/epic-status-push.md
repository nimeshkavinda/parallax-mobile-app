---
type: epic
title: "Merchants hear about status changes"
parent: "initiative-order-shipping-insights"
okrs: [OKR-1]
sources:
  - _bmad-output/initiative-order-shipping-insights/initiative-order-shipping-insights.md
companions:
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md
  - _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md
  - _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-1-blaze-and-status-function.md
covers: [E05, E05-REQ-01, E05-REQ-02, REQ-02, REQ-03, REQ-04, REQ-05]
invariants: [INV-3, INV-4, INV-5]
after: []
refined: true
risk: high
---

# Merchants hear about status changes

## Description

A status change sent from Postman goes through the `updateOrderStatus` Cloud Function into Firestore, and a trigger pushes it to the merchant's phone, where a tap opens the order ([initiative](../../initiative-order-shipping-insights.md), capability E05). As the last epic it also holds the README and pre-ship gate story (REQ-02 to REQ-05).

## Outcome

A merchant learns of a status change on their phone within the demo, and a reviewer can set up and run the whole app from the README.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | Required features demoable end to end | 0 of 5 capabilities | All of E01–E05 run on the Android emulator against the mock backend | Passable, plus unit tests on critical logic pass and the README meets REQ-02 to REQ-04 | Good, plus the app builds and runs on the iOS simulator | Live run-through on the Android emulator before submission | S1, S2, S3, S4 |

## Invariants

- **INV-3, Layering:** Business logic shall live outside UI widgets, in a BLoC, MVC or MVVM layer.
- **INV-4, Failures:** IF an operation fails, THEN the app shall show a user-facing error message instead of crashing.
- **INV-5, Secrets:** The repository shall contain no API keys, Firebase service credentials or private keys.

## Requirements

- **E05-REQ-01:** When an order's status changes, the app shall receive a Firebase push notification naming the new status.
- **E05-REQ-02:** The backend shall expose an API call that changes an order's status.
- **REQ-02:** The README shall document app setup and mock server configuration, and link the mock server.
- **REQ-03:** The README shall describe the implementation approach and the challenges faced.
- **REQ-04:** The README shall list covered and uncovered requirements separately.
- **REQ-05:** The source code shall be published in a public GitHub repository.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **S1** | `updateOrderStatus` Function, key check, status vocabulary, Postman request | E05-REQ-02 | INV-5 | OKR-1 |
| **S2** | Trigger push to the merchant topic and PushService tap routing | E05-REQ-01 | INV-3, INV-4 | OKR-1 |
| **S3** | Notifications list behind the bell (cut 3) | E05-REQ-01 | INV-3, INV-4 | OKR-1 |
| **S4** | README, known limits and pre-ship gate | REQ-02, REQ-03, REQ-04, REQ-05 | INV-5 | OKR-1 |

## Done when

- A status change made from Postman produces a push notification on the Android emulator naming the new status (E05-REQ-01, E05-REQ-02).
- Tapping that push opens the order's detail sheet with the new status chip.
- Functions tests pass for 401 on a missing or wrong key and 400 on an unknown status; `flutter test` passes (OKR-1 Good).
- The README meets REQ-02 to REQ-04, and a secret scan of the repository finds nothing (INV-5).
- Every public class, method and widget in this epic's code carries a `///` doc comment, and each feature's main file opens with a library doc comment (spine Consistency conventions, Comments; the brief asks to thoroughly comment the code).

## Boundaries

- Non-goal: iOS push; push is demoed on Android.
- Non-goal: merchant isolation in Firebase rules; the README lists it as a known limit (AD-5).
- Touch point: the order detail sheet route; owner: epic-orders.
- Touch point: topic subscribe and unsubscribe at login and logout; owner here, called from epic-sign-in's `SessionCubit`.

## References

- parent: _bmad-output/initiative-order-shipping-insights/initiative-order-shipping-insights.md, sections Capabilities, Requirements and Done when
- design: _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#key-flows
- architecture: _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md (AD-6, AD-7, AD-8, AD-11)

## Notes

- Decision: 2026-12-12, user chose. No per-epic UX or architecture run; stories cite the initiative System UX (DESIGN.md, EXPERIENCE.md) and the architecture spine AD-n directly.
- Decision: 2026-12-12, user chose. Every story is detailed now as a Refined Story, so any story can be built without coming back.
- Decision: 2026-12-12, user chose. The README and pre-ship gate story (REQ-02 to REQ-05) is the last story of this epic, not a sixth epic.
