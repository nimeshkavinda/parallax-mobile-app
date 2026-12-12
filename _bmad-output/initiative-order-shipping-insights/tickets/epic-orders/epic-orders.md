---
type: epic
title: "Merchants work with orders by status"
parent: "initiative-order-shipping-insights"
okrs: [OKR-1]
sources:
  - _bmad-output/initiative-order-shipping-insights/initiative-order-shipping-insights.md
companions:
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md
  - _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md
  - _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-2-mock-with-firestore-overlay.md
  - _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-3-excel-export.md
covers: [E03, E03-REQ-01, E03-REQ-02, E03-REQ-03, E03-REQ-04]
invariants: [INV-2, INV-3, INV-4, INV-5]
after: []
refined: true
risk: medium
---

# Merchants work with orders by status

## Description

A merchant lists orders by status, with live statuses overlaid from Firestore, exports the shown list to Excel, and reads and adds remarks on an order ([initiative](../../initiative-order-shipping-insights.md), capability E03).

## Outcome

A merchant finds the orders in any status, takes them away as a spreadsheet, and leaves remarks on an order.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | Required features demoable end to end | 0 of 5 capabilities | All of E01–E05 run on the Android emulator against the mock backend | Passable, plus unit tests on critical logic pass and the README meets REQ-02 to REQ-04 | Good, plus the app builds and runs on the iOS simulator | Live run-through on the Android emulator before submission | S1, S2, S3, S4, S5 |

## Invariants

- **INV-2, Figma:** Each screen shall follow the Figma design's layout, colors and components.
- **INV-3, Layering:** Business logic shall live outside UI widgets, in a BLoC, MVC or MVVM layer.
- **INV-4, Failures:** IF an operation fails, THEN the app shall show a user-facing error message instead of crashing.
- **INV-5, Secrets:** The repository shall contain no API keys, Firebase service credentials or private keys.

## Requirements

- **E03-REQ-01:** The orders section shall list orders separately for each order status.
- **E03-REQ-02:** When the merchant requests a download, the app shall export orders as an Excel file.
- **E03-REQ-03:** The app shall show the remarks added to an order.
- **E03-REQ-04:** When the merchant submits a remark, the app shall add it to that order's remarks.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **S1** | My Orders grid and per-status list with the Firestore status overlay | E03-REQ-01 | INV-2, INV-3, INV-4 | OKR-1 |
| **S2** | Excel export of the shown list to Downloads | E03-REQ-02 | INV-3, INV-4 | OKR-1 |
| **S3** | Export upload to Cloud Storage with metadata (cut 1) | E03-REQ-02 | INV-4, INV-5 | OKR-1 |
| **S4** | Detail sheet, remarks tab and add remark for the session | E03-REQ-03, E03-REQ-04 | INV-2, INV-3, INV-4 | OKR-1 |
| **S5** | Remarks persisted in Firestore (cut 4) | E03-REQ-03, E03-REQ-04 | INV-4, INV-5 | OKR-1 |

## Done when

- On the Android emulator, each status tile opens only that status's orders, and a Firestore status change shows on refresh (E03-REQ-01, AD-4).
- The Cancelled list exports to Downloads as `cancelled-orders.xlsx` with the rows shown (E03-REQ-02).
- An order's General Remark tab shows its remarks newest first, and an added remark appears on top (E03-REQ-03, E03-REQ-04).
- `flutter test` passes, including plain unit tests of the `OrdersRepository` overlay merge (OKR-1 Good).
- With S3 and S5 cut, S2 and S4 still meet E03-REQ-02 and E03-REQ-04, and the README says so (cut order).
- Every public class, method and widget in this epic's code carries a `///` doc comment, and each feature's main file opens with a library doc comment (spine Consistency conventions, Comments; the brief asks to thoroughly comment the code).

## Boundaries

- Non-goal: Order History and Invoice History tabs (stretch); they never appear empty.
- Non-goal: the app writing order statuses; only epic-status-push's Function writes them (AD-4, AD-6).
- Touch point: the status vocabulary map; owner: epic-dashboard.
- Note: stories 3.3 and 3.5 both edit `firestore.rules` with no order between them; both are cut stories, so the only risk is a merge conflict.
- Touch point: the order detail sheet route `/orders/:orderId`; epic-status-push opens it from a push tap.

## References

- parent: _bmad-output/initiative-order-shipping-insights/initiative-order-shipping-insights.md, sections Capabilities and Requirements
- design: _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md#components
- design: _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#key-flows
- architecture: _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md (AD-3, AD-4, AD-5, AD-9, AD-11)

## Notes

- Decision: 2026-12-12, user chose. No per-epic UX or architecture run; stories cite the initiative System UX (DESIGN.md, EXPERIENCE.md) and the architecture spine AD-n directly.
- Decision: 2026-12-12, user chose. Every story is detailed now as a Refined Story, so any story can be built without coming back.
- Decision: 2026-12-12, Sofia's slicing call. Cut 1 (Storage upload) and cut 4 (Firestore remarks) are their own stories, S3 and S5, so they can be dropped whole; S2 and S4 build the fallbacks. Cut 2 (live tile counts) is one marked criterion in S1, too small for a story.
