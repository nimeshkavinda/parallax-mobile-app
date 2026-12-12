---
type: epic
title: "Merchants read their shipping statistics"
parent: "initiative-order-shipping-insights"
okrs: [OKR-1]
sources:
  - _bmad-output/initiative-order-shipping-insights/initiative-order-shipping-insights.md
companions:
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md
  - _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md
covers: [E02, E02-REQ-01, E02-REQ-02, E02-REQ-03]
invariants: [INV-2, INV-3, INV-4]
after: []
refined: true
risk: medium
---

# Merchants read their shipping statistics

## Description

A signed-in merchant reads order, finance and status statistics on the dashboard, then opens per-status detail ([initiative](../../initiative-order-shipping-insights.md), capability E02). Numbers come from the mock unchanged (AD-4).

## Outcome

A merchant sees today's order, finance and status picture on one screen, matching Dashboard 4 and Dashboard 6.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | Required features demoable end to end | 0 of 5 capabilities | All of E01–E05 run on the Android emulator against the mock backend | Passable, plus unit tests on critical logic pass and the README meets REQ-02 to REQ-04 | Good, plus the app builds and runs on the iOS simulator | Live run-through on the Android emulator before submission | S1, S2 |

## Invariants

- **INV-2, Figma:** Each screen shall follow the Figma design's layout, colors and components.
- **INV-3, Layering:** Business logic shall live outside UI widgets, in a BLoC, MVC or MVVM layer.
- **INV-4, Failures:** IF an operation fails, THEN the app shall show a user-facing error message instead of crashing.

## Requirements

- **E02-REQ-01:** The dashboard shall show an order statistics widget.
- **E02-REQ-02:** The dashboard shall show a finance statistics widget.
- **E02-REQ-03:** The dashboard shall show a status statistics widget.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **S1** | Dashboard cards from the mock with loading, error, refresh and offline cache | E02-REQ-01, E02-REQ-02, E02-REQ-03 | INV-2, INV-3, INV-4 | OKR-1 |
| **S2** | Status Statistics accordion with ratio ring and the one status vocabulary map | E02-REQ-03 | INV-2, INV-3, INV-4 | OKR-1 |

## Done when

- After login on the Android emulator, the three dashboard cards show the mock numbers (E02-REQ-01 to E02-REQ-03, OKR-1).
- Status Statistics opens on Pickup Rider Assigned with 76 orders, LKR 50,371.50 and a 67% ring (E02-REQ-03).
- `flutter test` passes with `bloc_test` coverage of the dashboard Cubit and a test that the status map holds the nine names (OKR-1 Good, AD-11).
- A failed load shows "Can't load dashboard." with Retry, never a blank screen (INV-4).
- Every public class, method and widget in this epic's code carries a `///` doc comment, and each feature's main file opens with a library doc comment (spine Consistency conventions, Comments; the brief asks to thoroughly comment the code).

## Boundaries

- Non-goal: dashboard numbers that follow live Firestore statuses; they stay as the mock gives them (AD-4).
- Touch point: the status vocabulary map; created here, reused by epic-orders and epic-status-push.

## References

- parent: _bmad-output/initiative-order-shipping-insights/initiative-order-shipping-insights.md, sections Capabilities and Requirements
- design: _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md#components
- design: _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#status-vocabulary
- architecture: _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md (AD-3, AD-4, AD-11, AD-12)

## Notes

- Decision: 2026-12-12, user chose. No per-epic UX or architecture run; stories cite the initiative System UX (DESIGN.md, EXPERIENCE.md) and the architecture spine AD-n directly.
- Decision: 2026-12-12, user chose. Every story is detailed now as a Refined Story, so any story can be built without coming back.
- Decision: 2026-12-12, Sofia's ordering call. The status vocabulary map lands in story 2 here, because the Status Statistics legend is its first reader; the spine's contract index names E03 as owner, and E03 reuses it.
