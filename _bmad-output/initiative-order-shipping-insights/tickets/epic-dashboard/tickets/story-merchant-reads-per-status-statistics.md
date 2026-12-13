---
id: 2
type: story
title: "Merchant reads per-status statistics"
parent: epic-dashboard
covers: [E02-REQ-03]
okrs: [OKR-1]
invariants: [INV-2, INV-3, INV-4]
context: [_bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md, _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md]
after: [1]
refined: true
hitl: false
risk: low
---

# Merchant reads per-status statistics

## Description

"show details" opens Status Statistics: one accordion item per status with its order count, delivery charge and ratio ring. The one status vocabulary map, which later epics reuse, lands here because this legend is its first reader.

## Requirements

- **AD-11, One map:** The app shall hold the nine status names from EXPERIENCE Status Vocabulary, with badge color and chip style, in one `OrderStatus` map.
- **AD-11, Unknown status:** IF a status name is not in the map, THEN the `OrderStatus` map shall return the neutral chip and `status-7` badge.
- **AD-11, Names test:** `flutter test` shall assert that the `OrderStatus` map holds exactly the nine EXPERIENCE status names.
- **E02-REQ-03, Mock data:** The collection shall hold a per-status statistics example whose first status matches Dashboard 6.
- **E02-REQ-03, Accordion:** The Status Statistics screen shall show one accordion item per status, with its badge, name and a chevron.
- **E02-REQ-03, First open:** WHEN the screen loads, the accordion shall open its first item.
- **E02-REQ-03, One open:** WHEN the merchant opens an accordion item, the accordion shall close the item that was open.
- **E02-REQ-03, Open item:** An open item shall show "No of Orders", "Delivery Charge" and a "Ratio" line with its percentage.
- **E02-REQ-03, Ratio ring:** An open item shall show an `fl_chart` ring filled to the same percentage as its Ratio text, in the status's legend color.
- **E02-REQ-03, Reduced motion:** WHILE the system asks for reduced motion, the ratio ring shall render without animation.
- **E02-REQ-03, See more:** WHEN the merchant taps "see more", the screen shall add the remaining statuses to the same list.
- **INV-2, No color alone:** Each accordion item shall show its status name beside its badge.
- **INV-4, First load:** WHILE the first load runs, the Status Statistics screen shall show skeleton accordion items.
- **INV-4, Refresh:** WHEN the merchant pulls to refresh, the Status Statistics screen shall keep its data visible until new data arrives.
- **INV-4, Load error:** IF the load fails, THEN the Status Statistics screen shall show "Can't load status statistics." with a Retry button.
- **INV-3, Route scope:** The status statistics Cubit shall be provided in the `/dashboard/status` route builder and closed when the route is popped.
- **OKR-1, Tests:** `flutter test` shall pass with `bloc_test` cases for load success, failure and see more.

## Invariants & Boundaries

- Binding invariants: `INV-2` (Figma), `INV-3` (Layering), `INV-4` (Failures)
- Must not change: story 1's dashboard cards.
- The Cloud Functions mirror of the nine names, `functions/src/statuses.ts`, is epic-status-push story 1.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E02-REQ-03 | Tap "show details" | Accordion open on Pickup Rider Assigned: 76, LKR 50,371.50, 67% ring | Emulator run against the mock |
| One open | Open the second item | First item closes | Widget test |
| See more | Tap "see more" | Remaining statuses appended | `bloc_test`; widget test |
| AD-11 names | The `OrderStatus` map | Exactly the nine names | Unit test |
| AD-11 unknown | Status "Lost" | Neutral chip, `status-7` badge | Unit test |
| Load error | Fake repository returns `Err(server)` | Error card with Retry | `bloc_test` |

Verify: On the dashboard, tapping "show details" opens Status Statistics on Pickup Rider Assigned showing 76 orders, LKR 50,371.50 and a 67% ring.

## References

- parent: _bmad-output/initiative-order-shipping-insights/tickets/epic-dashboard/epic-dashboard.md, section Requirements
- design: _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md, sections Colors, Components
- design: _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#status-vocabulary
- design: _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#component-patterns
- design: _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#key-flows
- architecture: _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md (AD-1, AD-11)

## Notes

- The `OrderStatus` map goes in `lib/features/orders/data/order_status.dart`, the path the spine's contract index names.
- Decision: 2026-12-12, Sofia's ordering call. The `OrderStatus` map lands here, its first reader; the spine's contract index names E03 as owner and E03 reuses it (epic Notes).
- Skills: flutter-implement-json-serialization, dart-add-unit-test, flutter-add-widget-test, flutter-fix-layout-issues, dart-run-static-analysis. Run `dart-run-static-analysis` before the PR.
- Spine wins over skill: `flutter-implement-json-serialization` leans on freezed or code generation; this project uses hand-written `fromJson` and `toJson` (spine conventions table).
- Story 1 left /dashboard/status as a placeholder inside the shell with no back header; the Status Statistics screen needs the DESIGN back header (chevron and title) so the merchant can return without the system back gesture.
