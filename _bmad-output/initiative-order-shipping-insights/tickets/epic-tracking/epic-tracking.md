---
type: epic
title: "Merchants track an order's route"
parent: "initiative-order-shipping-insights"
okrs: [OKR-1]
sources:
  - _bmad-output/initiative-order-shipping-insights/initiative-order-shipping-insights.md
companions:
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md
  - _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md
covers: [E04, E04-REQ-01]
invariants: [INV-2, INV-3, INV-4, INV-5]
after: []
refined: true
risk: medium
---

# Merchants track an order's route

## Description

A merchant opens an order's transport route on a Google Map from the order list ([initiative](../../initiative-order-shipping-insights.md), capability E04). The route comes from simulated mock coordinates, not live GPS.

## Outcome

A merchant sees where a parcel is on its route from origin to destination warehouse.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | Required features demoable end to end | 0 of 5 capabilities | All of E01–E05 run on the Android emulator against the mock backend | Passable, plus unit tests on critical logic pass and the README meets REQ-02 to REQ-04 | Good, plus the app builds and runs on the iOS simulator | Live run-through on the Android emulator before submission | S1 |

## Invariants

- **INV-2, Figma:** Each screen shall follow the Figma design's layout, colors and components.
- **INV-3, Layering:** Business logic shall live outside UI widgets, in a BLoC, MVC or MVVM layer.
- **INV-4, Failures:** IF an operation fails, THEN the app shall show a user-facing error message instead of crashing.
- **INV-5, Secrets:** The repository shall contain no API keys, Firebase service credentials or private keys.

## Requirements

- **E04-REQ-01:** The app shall show an order's transport route on a map.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **S1** | Track order map with route, marker, info card and unavailable state | E04-REQ-01 | INV-2, INV-3, INV-4, INV-5 | OKR-1 |

## Done when

- On the Android emulator, Track order opens the route map with a marker and the info card (E04-REQ-01, OKR-1).
- An order with no route data, or a build with no Maps key, shows "Map unavailable for this order." (INV-4).
- `flutter test` passes with `bloc_test` coverage of the tracking Cubit (OKR-1 Good).
- The Maps key lives only in gitignored `android/local.properties` (INV-5).
- Every public class, method and widget in this epic's code carries a `///` doc comment, and each feature's main file opens with a library doc comment (spine Consistency conventions, Comments; the brief asks to thoroughly comment the code).

## Boundaries

- Non-goal: live GPS tracking.
- Touch point: the order row menu; owner: epic-orders.

## References

- parent: _bmad-output/initiative-order-shipping-insights/initiative-order-shipping-insights.md, sections Capabilities and Boundaries
- design: _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#component-patterns
- architecture: _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md (AD-3, AD-10)

## Notes

- Decision: 2026-12-12, user chose. No per-epic UX or architecture run; stories cite the initiative System UX (DESIGN.md, EXPERIENCE.md) and the architecture spine AD-n directly.
- Decision: 2026-12-12, user chose. Every story is detailed now as a Refined Story, so any story can be built without coming back.
