---
title: Merchant browses orders by status
type: feature
ticket: 1
created: '2026-12-13'
status: built
baseline_revision: '02e3d9386e2f54e84219155777aee56d29598c51'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
followup_review_recommended: true
context: [.claude/skills/firebase-firestore/SKILL.md, .claude/skills/firestore-rules-creation/SKILL.md, .claude/skills/flutter-implement-json-serialization/SKILL.md, .claude/skills/dart-add-unit-test/SKILL.md, .claude/skills/flutter-add-widget-test/SKILL.md, .claude/skills/dart-run-static-analysis/SKILL.md, AGENTS.md, _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md, _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-2-mock-with-firestore-overlay.md]
warnings: []
deferred: []
---

<intent-contract>

## Intent

**Traces:** E03-REQ-01, INV-2, INV-3, INV-4, OKR-1

The drawer leads to a placeholder. Merchants need to find orders by current status. Combine mock orders with Firestore statuses before counting or filtering.

## Boundaries & Constraints

**Always:** INV-2 follows Merchant Orders 8 and 3. INV-3 keeps filtering outside widgets. INV-4 provides loading, recovery and empty states.

**Never:** Client status writes, deployments, dashboard count changes, export (3.2), rows opening details (3.4), or tracking menus (4.1).

## I/O & Edge-Case Matrix

| ID | Scenario | Input | Outcome | Recovery |
|---|---|---|---|---|
| E03-REQ-01 | Overlay | When a matching document exists | Its status shall replace the mock value before counting and filtering | On read failure log and use mock data |
| INV-2 | Grid | When orders load | Two columns shall show icons, names and merged counts | Include zero counts |
| INV-3 | List | When a tile opens | Only matching IDs and named OrderStatus chips shall appear | All Orders shows all rows |
| INV-4 | First request | While waiting | Both screens shall show skeletons | On failure show "Can't load orders." and Retry |
| INV-4 | Refresh | While refreshing | Both screens shall retain visible data | Report a failed refresh |
| INV-4 | Empty | When a filter matches nothing | Show the badge and "No {status} orders." | Allow refresh |
| OKR-1 | Status change | When a cancelled order becomes Delivered | Refresh shall update its chip and both counts | Verify with local emulators |

</intent-contract>

## Code Map

- `lib/app/{app,router,app_routes}.dart` provides repositories above the signed-in shell. Extend sessionRedirect for nested paths.
- `lib/core/network/api_client.dart` already supplies bearer auth. Reuse failureMessage and BackHeader.
- `lib/features/orders/data/order_status.dart` owns the nine statuses. Use the existing images and theme.
- `firebase.json` contains Flutter registration. Preserve it.

## Tasks & Acceptance

- [x] `postman/parallax-mock.postman_collection.json` and `postman/README.md` add GET /orders with unique IDs in several statuses including CF0003034 Confirmed and CFC0060300 Cancelled.
- [x] `pubspec.yaml` and `lib/features/orders/data/` add cloud_firestore, Order and OrdersRepository with an injectable bounded status read.
- [x] `lib/features/orders/cubit/` load and refresh with route-owned OrdersCubit. Derive counts and filtered lists from merged data.
- [x] `lib/features/orders/view/` replace the placeholder with the grid and list. Wire both through `lib/app/`.
- [x] `firestore.rules` and `firebase.json` allow authenticated status reads only. Test against local Auth and Firestore.
- [x] `test/features/orders/` and `test/app/router_test.dart` exercise the matrix, parsing, overlay precedence, counts, Cubit success, empty, failure, fallback and protected navigation.

**Acceptance Criteria:**
- E03-REQ-01: When a tile is tapped, the router shall open /orders/status/:status.
- INV-3: When the list pops, its Cubit shall close.
- INV-2: The list shall expose a labelled Back action and fit at 1.3 text scale.
- OKR-1: Signed-out reads and all client writes shall fail in the rules emulator.

## Implementation Notes

The default database uses Standard edition. The app reads only matching order IDs. Firestore failures fall back to the mock after at most five seconds. The two pickup tiles follow the eight reference tiles.

## Plan Change Log

## Review Triage Log

### 2026-12-13 review
Two medium findings, both patched. No deferred or rejected findings.
- Back showed old counts until another pull. The grid now reloads after the list pops. The router regression failed before the fix.
- An earlier pull could block that reload. The new request takes precedence, and the delayed response test checks the final counts.

## Design Notes

Use the full workflow because the feature spans routing, state, network and access control. Share load and refresh logic across both routes. Use a null filter for All Orders.

## Verification

Run `flutter analyze --fatal-infos`, `flutter test` and local rules tests. On Pixel, open Cancelled, check the filter, then refresh All Orders after a local status change.


## Auto Run Result

Status: built

The files listed under Tasks implement the grid, filters, status overlay, mock examples and access rules. Analysis, Flutter tests, iOS simulator build and local rules tests passed. On Pixel, changing one local status moved a Cancelled order to Delivered on refresh. A mock outage preserved rows and Retry recovered. Stopping Firestore restored mock values.

Two medium fixes warrant a follow-up check of Back during slow reads. Rules allow every authenticated demo account to read statuses. No production deployment is part of this change.
