---
id: 2
type: story
title: "Merchant exports an order list to Excel"
parent: epic-orders
covers: [E03-REQ-02]
okrs: [OKR-1]
invariants: [INV-3, INV-4]
context: [_bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-3-excel-export.md]
after: [1]
refined: true
hitl: false
risk: medium
---

# Merchant exports an order list to Excel

## Description

The download icon saves the list currently shown as an `.xlsx` file in Downloads and offers to open it. The local save is the merchant's success result; story 3 adds the Cloud Storage copy.

## Requirements

- **E03-REQ-02 — Download icon:** The order list's back header shall show a download icon with a semantic label.
- **E03-REQ-02 — Disabled when empty:** WHILE the order list is empty, the download icon shall be disabled.
- **E03-REQ-02 — Build file:** WHEN the merchant taps the download icon, `ExportRepository` shall build an `.xlsx` file with one row per order in the list shown.
- **E03-REQ-02 — Save:** WHEN the file is built, `ExportRepository` shall save it to the device's Downloads folder as `<status>-orders.xlsx`.
- **E03-REQ-02 — File name:** `ExportRepository` shall form `<status>` from the status name in lowercase with hyphens, or `all` for All Orders.
- **E03-REQ-02 — Progress:** WHILE the export runs, the app shall show a progress snackbar.
- **E03-REQ-02 — Success:** WHEN the save succeeds, the app shall show "Orders saved to Downloads as `<status>-orders.xlsx`." with an Open action.
- **E03-REQ-02 — Open:** WHEN the merchant taps Open, the app shall hand the saved file to the device's default app for `.xlsx` files.
- **E03-REQ-02 — No app:** IF no installed app opens `.xlsx` files, THEN the Open action shall show "No app can open this file."
- **E03-REQ-02 — Save failure:** IF the permission or the write fails, THEN the app shall show "Couldn't save the file." with a Retry action.
- **INV-3 — Route scope:** The export Cubit shall be provided in the order list's route builder and closed when the route is popped.
- **OKR-1 — Tests:** `flutter test` shall pass with `bloc_test` cases for export success, save failure and an empty list.

## Invariants & Boundaries

- Binding invariants: `INV-3` (Layering), `INV-4` (Failures)
- Must not change: story 1's list contents; the file holds exactly the rows shown.
- Out of this story: the Cloud Storage upload and metadata (story 3, cut 1).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E03-REQ-02 | Cancelled list, tap download | Progress, then "Orders saved to Downloads as cancelled-orders.xlsx." | Emulator run |
| Rows match | Open the saved file | Same orders as the list | Emulator run |
| No app | Emulator with no spreadsheet app, tap Open | "No app can open this file."; file still in Downloads | Emulator run |
| Slug | Pickup Rider Assigned list | `pickup-rider-assigned-orders.xlsx` | Unit test |
| Empty | A status with no orders | Download icon disabled | Widget test |
| Save failure | Fake repository returns `Err(storage)` | "Couldn't save the file." with Retry | `bloc_test` |

Verify: From the Cancelled list, tapping download shows "Orders saved to Downloads as cancelled-orders.xlsx.", and Open shows the same rows in a spreadsheet app.

## References

- parent — _bmad-output/initiative-order-shipping-insights/tickets/epic-orders/epic-orders.md, section Requirements
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md, section Components (back header, asset map)
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#component-patterns
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#key-flows
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#state-patterns
- architecture — _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md (AD-9, section Explicitly deferred decisions)
- architecture — _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-3-excel-export.md

## Notes

- Builder step first: confirm the `excel` package writes a small two-row `.xlsx` on Dart 3.14. If it fails, use `syncfusion_flutter_xlsio` after confirming its license allows this use, and record the choice in the plan.
- Decision: 2026-12-12, user chose. With no app for `.xlsx`, Open shows "No app can open this file."; the demo installs a spreadsheet app first.
- How the file reaches Downloads on Android (the MediaStore package) is the builder's choice here, deferred by the spine.
- Skills: dart-add-unit-test, flutter-add-widget-test, dart-run-static-analysis. Run `dart-run-static-analysis` before the PR.
