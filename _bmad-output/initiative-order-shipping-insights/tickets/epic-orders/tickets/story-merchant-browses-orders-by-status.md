---
id: 1
type: story
title: "Merchant browses orders by status"
parent: epic-orders
covers: [E03-REQ-01]
okrs: [OKR-1]
invariants: [INV-2, INV-3, INV-4]
context: [_bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md, _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-2-mock-with-firestore-overlay.md]
after: ['1.3', '2.2']
refined: true
hitl: false
risk: medium
---

# Merchant browses orders by status

## Description

My Orders shows the status tile grid, and each tile opens that status's order list. `OrdersRepository` overlays live statuses from Firestore on the mock orders, so a status set through the status API shows on refresh.

## Requirements

- **E03-REQ-01 — Mock data:** The collection shall hold an orders example with orders in several statuses, using the mock order IDs.
- **E03-REQ-01 — Tile grid:** The `/orders` screen shall show a 2-column grid of status tiles, each with icon, count and status name, plus an All Orders tile.
- **E03-REQ-01 — Status list:** WHEN the merchant taps a status tile, the router shall open `/orders/status/:status` listing only orders in that status.
- **E03-REQ-01 — All orders:** WHEN the merchant taps the All Orders tile, the router shall open the unfiltered order list.
- **E03-REQ-01 — Order row:** Each order row shall show the order ID and a status chip that carries the status name.
- **Accessibility — Back label:** The order list's back button shall carry a semantic label.
- **AD-11 — Chip colors:** The order list shall take each chip's style from the `OrderStatus` map.
- **AD-4 — Status overlay:** WHEN `OrdersRepository` loads orders, it shall replace each mock status with the status in `orderStatus/{orderId}` where that document exists.
- **AD-4 — Overlay failure:** IF the Firestore status read fails, THEN `OrdersRepository` shall return the mock statuses and log the failure.
- **AD-4 — Live tile counts (cut 2):** The My Orders tile counts shall come from the merged order list.
- **AD-5 — Status rule:** `firestore.rules` shall allow signed-in clients to read `orderStatus` and deny every client write to it.
- **INV-4 — Empty list:** IF a status has no orders, THEN the order list shall show "No `{status}` orders." with the status badge icon.
- **INV-4 — First load:** WHILE the first load runs, My Orders and the order list shall show skeleton tiles or rows.
- **INV-4 — Refresh:** WHEN the merchant pulls to refresh, My Orders and the order list shall keep their data visible until new data arrives.
- **INV-4 — Load error:** IF the orders load fails, THEN the screen shall show "Can't load orders." with a Retry button.
- **INV-3 — Route scope:** The orders list Cubit shall be provided in its route builder and closed when the route is popped.
- **OKR-1 — Overlay tests:** `flutter test` shall pass with plain unit tests showing a Firestore status beats the mock status and tile counts follow the merged list.
- **OKR-1 — Cubit tests:** `flutter test` shall pass with `bloc_test` cases for load success, empty, failure and overlay failure.

## Invariants & Boundaries

- Binding invariants: `INV-2` (Figma), `INV-3` (Layering), `INV-4` (Failures)
- Must not change: the app never writes `orderStatus` (AD-4); only epic-status-push story 1's Function does.
- Out of this story: row tap and the kebab menu (story 4 and epic-tracking), and the download icon (story 2).
- Cut 2: if dropped, tiles show the mock counts and chips still show the live status on refresh.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E03-REQ-01 | Drawer, My Orders, Cancelled tile | Only cancelled orders, each with the cancelled chip | Emulator run against the mock |
| AD-4 overlay | Create `orderStatus/<a mock id>` = Delivered in the console, refresh | That order's chip says Delivered | Emulator run; unit test |
| AD-4 failure | Fake Firestore source throws | List with mock statuses; failure logged | Unit test |
| Cut 2 counts | Merged list moves one order to Delivered | Delivered tile count +1, its old tile -1 | Unit test |
| Empty | A status with no orders | "No `{status}` orders." | Widget test |
| AD-5 rule | Client write to `orderStatus` | Denied | Firestore rules emulator test or console Rules Playground |

Verify: From the drawer, My Orders, then the Cancelled tile lists only cancelled orders; after setting a mock order's `orderStatus` document to Delivered in the Firebase console, a pull to refresh shows that order's chip as Delivered.

## References

- parent — _bmad-output/initiative-order-shipping-insights/tickets/epic-orders/epic-orders.md, section Requirements
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md, sections Layout & Spacing, Components
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#information-architecture
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#status-vocabulary
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#state-patterns
- architecture — _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md (AD-3, AD-4, AD-5, AD-11)
- architecture — _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-2-mock-with-firestore-overlay.md

## Notes

- Decision: 2026-12-12, user chose. If the Firestore status read fails but the mock loads, the list shows the mock statuses and logs the failure.
- Decision: 2026-12-12, user approved (memlog). Live tile counts are cut 2; the criterion above is the droppable part.
- Skills: firebase-firestore, firestore-rules-creation, flutter-implement-json-serialization, dart-add-unit-test, flutter-add-widget-test, dart-run-static-analysis. Run `dart-run-static-analysis` before the PR.
- Spine wins over skill: `flutter-implement-json-serialization` leans on freezed or code generation; this project uses hand-written `fromJson` and `toJson` (spine conventions table).
