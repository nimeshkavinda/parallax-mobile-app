---
title: Merchant exports an order list to Excel
type: feature
ticket: 2
created: '2026-12-13'
status: built
baseline_revision: 'ce9b8a57078d426527ef03418b97e1ecc1ef2d15'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
followup_review_recommended: false
context: [AGENTS.md, .claude/skills/dart-add-unit-test/SKILL.md, .claude/skills/flutter-add-widget-test/SKILL.md, .claude/skills/dart-run-static-analysis/SKILL.md, _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md, _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-3-excel-export.md]
warnings: []
deferred: []
---

<intent-contract>

## Intent

**Traces:** E03-REQ-02, INV-3, INV-4, OKR-1

Merchants need the orders they see in a workbook. Save their current list to Android Downloads and offer to open that file.

## Boundaries & Constraints

**Always:** INV-3 keeps export logic in a route-owned Cubit and repository. INV-4 maps failures through failureMessage.

**Never:** Change the list, fetch it again for export, upload to Storage or Firestore (3.3), or add remarks (3.4). No device, cloud, global installs, commits or publication during implementation.

## I/O & Edge-Case Matrix

| ID | Scenario | Input | Outcome | Recovery |
|---|---|---|---|---|
| E03-REQ-02 | Selection | When download starts | Save one row per displayed ID and status in list order, including leading zeros | Preserve IDs as text |
| E03-REQ-02 | Naming | When a status is selected | Lowercase and hyphenate it as in pickup-rider-assigned-orders.xlsx | Use all-orders.xlsx for All Orders |
| INV-3 | Empty | While there are no rows | Disable download | No write |
| E03-REQ-02 | Save | While saving | Show progress in a snackbar | On success show "Orders saved to Downloads as cancelled-orders.xlsx." with the actual name and Open |
| INV-4 | Save failure | If permission or write fails | Show "Couldn't save the file." | Retry the displayed list |
| E03-REQ-02 | Open | When Open is tapped | Hand the saved file to the default spreadsheet app | If unavailable show "No app can open this file." |

</intent-contract>

## Code Map

- lib/features/orders/view/orders_body.dart owns the local ScaffoldMessenger and BackHeader. Use its trailing slot on the list only.
- lib/features/orders/cubit/orders_state.dart exposes OrdersLoaded.orders with the filter and overlay applied.
- lib/app/router.dart provides the list Cubit on status/:status. Keep the grid unchanged.

## Tasks & Acceptance

- [x] In pubspec.yaml confirm excel ^4.0.6 writes two rows with equatable ^2.1.0 without overrides.
- [x] In lib/features/orders/data/export_repository.dart build the workbook and call Android MediaStore via android/app/src/main/kotlin/com/nimeshkavinda/parallax_mobile_app/MainActivity.kt. Return Result and open the saved content URI with read access.
- [x] In lib/core/errors/ centralize missing viewer copy. In lib/features/orders/cubit/ handle save, retry, open and route disposal. Provide the Cubit in lib/app/router.dart.
- [x] In lib/features/orders/view/ connect the list and snackbars. Copy icon-download.png from the assignment assets into assets/images.
- [x] In test/features/orders/ cover the matrix with decoded real bytes, bloc_test and widget tests.

**Acceptance Criteria:**
- E03-REQ-02: When the list opens, the back header shall expose a labelled download icon.
- INV-3: When the route pops, its export Cubit shall close.
- OKR-1: When flutter test runs, export success, save failure and empty list Cubit tests shall pass.

## Implementation Notes

The workbook uses text cells for both columns. The excel package works with equatable 2.1.0 without overrides. Android 10 and later use MediaStore Downloads. Older Android versions request write access and register the file with MediaStore. Open uses the returned URI even if Downloads renamed a duplicate.

The original baseline and the My Orders squash commit have identical trees. Verification ran again on develop commit eee26887b9b92f15452890b3bf210cd0983fa77b.

## Plan Change Log

## Review Triage Log

### 2026-12-13 review pass

Two findings, one medium and one low. No high, false or uncertain findings.

- `[medium]` `[patch]` A refresh could remove export progress or Open. OrdersBody now waits until export feedback closes before displaying a refresh error that still applies.
- `[low]` `[patch]` Retry stayed available when refresh emptied the list. The screen now removes that action and omits it if the save fails after the list empties.

## Design Notes

The full route covers native storage, Flutter UI and workbook encoding. Keep the saved URI separate from the display name so Open reaches the correct download.

## Verification

- `flutter analyze --fatal-infos` and `flutter test` must pass.
- `git diff --check` must report no whitespace errors.

## Auto Run Result

Status: built

The list exports its current rows without a second read. The grid stays unchanged.

- pubspec.yaml and pubspec.lock resolve the workbook library.
- MainActivity.kt and AndroidManifest.xml save and open downloads.
- app.dart and router.dart supply the repository and close the export Cubit with the route.
- The orders data, cubit and view files handle encoding, progress and actions. The download image supplies the header icon.
- The core error files cover missing viewers. Tests cover the bytes, route, messages, refresh and retry.

Review patched one medium and one low finding. None deferred or rejected. No further code review recommended.

All 257 Flutter tests passed. Fatal-info analysis, the Android debug build, whitespace checks and Gitleaks passed. No Functions package was present. The Android Downloads write, legacy permission prompt and external viewer still need a device run.
