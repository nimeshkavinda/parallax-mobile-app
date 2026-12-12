---
id: 1
type: story
title: "Merchant tracks an order's route on a map"
parent: epic-tracking
covers: [E04-REQ-01]
okrs: [OKR-1]
invariants: [INV-2, INV-3, INV-4, INV-5]
context: [_bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md, _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md]
after: ["3.1", "3.4"]
refined: true
hitl: true
risk: medium
---

# Merchant tracks an order's route on a map

## Description

Track order in an order row's menu opens a full-screen Google Map with the route, a marker at the parcel's current point and an info card. A person creates the restricted Maps key, which stays out of git.

## Requirements

- **E04-REQ-01 — Mock data:** The collection shall hold a route example with origin and destination warehouses, route points and a current point.
- **E04-REQ-01 — Menu item:** The order row's kebab menu shall offer Track order.
- **E04-REQ-01 — Open map:** WHEN the merchant taps Track order, the router shall open `/orders/:orderId/track` with a full-screen Google Map.
- **E04-REQ-01 — Route line:** The map shall draw the route as a brand-blue polyline from the origin to the destination warehouse.
- **E04-REQ-01 — Marker:** The map shall show a marker at the route's current point.
- **E04-REQ-01 — Camera:** WHEN the map opens, the camera shall fit the origin, destination and current marker above the info card.
- **E04-REQ-01 — Info card:** The map screen shall show an info card with the order ID, its status chip, and the origin and destination cities.
- **INV-4 — No route:** IF the order has no route data, THEN the info card shall show "Map unavailable for this order."
- **INV-4 — No key:** IF the build has no Maps key, THEN the info card shall show "Map unavailable for this order."
- **INV-4 — Load error:** IF the route load fails, THEN the screen shall show "Can't load route." with a Retry button.
- **INV-5 — Key location:** The Maps key shall live only in the gitignored `android/local.properties` and reach the manifest through a placeholder.
- **INV-3 — Route scope:** The tracking Cubit shall be provided in the `/orders/:orderId/track` route builder and closed when the route is popped.
- **OKR-1 — Tests:** `flutter test` shall pass with `bloc_test` cases for a route, no route data and a load failure.

## Invariants & Boundaries

- Binding invariants: `INV-2` (Figma), `INV-3` (Layering), `INV-4` (Failures), `INV-5` (Secrets)
- Must not change: the other kebab menu items from epic-orders story 4.
- Non-goal: live GPS; the route is simulated mock data.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E04-REQ-01 | Track order on an order with a route | Map from Nugegoda to Colombo 01; marker; card with ID, chip and cities | Emulator run against the mock |
| Camera | Open the map | Whole route visible above the card | Emulator run |
| No route | Order with no route example | "Map unavailable for this order." | `bloc_test`; emulator run |
| INV-5 | `git status` after adding the key | `local.properties` not listed; no key in tracked files | CLI and secret scan |

Verify: Track order on a mock order opens the map from Nugegoda to Colombo 01 with a marker and the status chip; an order with no route shows "Map unavailable for this order." and back returns to the list.

## References

- parent — _bmad-output/initiative-order-shipping-insights/tickets/epic-tracking/epic-tracking.md, section Requirements
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md, section Colors (brand blue)
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#component-patterns
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#key-flows
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#state-patterns
- architecture — _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md (AD-3, AD-10, section Explicitly deferred decisions)

## Notes

- The person step: create a Maps SDK for Android key restricted to the app's package name and debug SHA-1, and put it in `android/local.properties`.
- Decision: 2026-12-12, user chose. The map camera opens fitted to the whole route, above the info card.
- The route data shape is the builder's choice here, deferred by the spine.
- Skills: google-maps-platform, flutter-setup-declarative-routing, flutter-implement-json-serialization, dart-add-unit-test, flutter-add-widget-test, dart-run-static-analysis. Run `dart-run-static-analysis` before the PR.
- Spine wins over skill: `flutter-implement-json-serialization` leans on freezed or code generation; this project uses hand-written `fromJson` and `toJson` (spine conventions table).
