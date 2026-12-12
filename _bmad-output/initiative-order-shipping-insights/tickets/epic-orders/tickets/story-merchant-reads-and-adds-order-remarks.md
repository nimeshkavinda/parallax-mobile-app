---
id: 4
type: story
title: "Merchant reads and adds order remarks"
parent: epic-orders
covers: [E03-REQ-03, E03-REQ-04]
okrs: [OKR-1]
invariants: [INV-2, INV-3, INV-4]
context: [_bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md, _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md]
after: [1]
refined: true
hitl: false
risk: medium
---

# Merchant reads and adds order remarks

## Description

An order row opens the detail sheet with its summary timeline and General Remark tab, where the merchant reads remarks and adds one that shows at the top. Added remarks live in memory for the session; story 5 persists them.

## Requirements

- **E03-REQ-03 — Mock data:** The collection shall hold an order detail example for CF0003034 with a summary timeline and three remarks.
- **E03-REQ-03 — Open sheet:** WHEN the merchant taps an order row, the router shall open `/orders/:orderId` as a full-height modal detail sheet.
- **E03-REQ-03 — Row menu:** The order row's kebab menu shall offer View details and Add remark.
- **E03-REQ-04 — Menu add:** WHEN the merchant taps Add remark in the kebab menu, the app shall open the detail sheet on the add-remark form.
- **Accessibility — Labels:** The kebab menu button and the sheet's close button shall carry semantic labels.
- **E03-REQ-03 — Status chip:** The detail sheet shall show the order's status chip, using the `orderStatus/{orderId}` status where that document exists.
- **E03-REQ-03 — Summary:** The detail sheet shall show the order summary timeline, newest entry first.
- **E03-REQ-03 — Tabs:** The detail sheet shall show only the General Remark tab below the summary.
- **E03-REQ-03 — Scroll to tabs:** WHEN the merchant taps the double chevron, the detail sheet shall scroll to the tabs.
- **E03-REQ-03 — Remarks:** The General Remark tab shall list the order's remarks newest first, each with its author and time.
- **E03-REQ-03 — No remarks:** IF an order has no remarks, THEN the tab shall show "No remarks yet." with the add button visible.
- **E03-REQ-03 — Dismiss:** WHEN the merchant taps the close X or swipes down, the app shall close the detail sheet.
- **E03-REQ-03 — Back:** WHEN the merchant presses Android back with the sheet open, the app shall close the sheet before popping the stack.
- **E03-REQ-04 — Add form:** WHEN the merchant taps the add button, the detail sheet shall replace its content with a multiline field and an "Add remark" button.
- **E03-REQ-04 — No nested modal:** The add-remark form shall open inside the detail sheet, never as a second modal.
- **E03-REQ-04 — Empty blocked:** IF the remark is empty on submit, THEN the form shall show "Write a remark first."
- **E03-REQ-04 — Length:** The remark field shall accept 1 to 500 characters.
- **E03-REQ-04 — Added:** WHEN the merchant submits a valid remark, the timeline shall show it at the top with the merchant's name and the current time.
- **E03-REQ-04 — Clear:** WHEN a remark is added, the form shall clear its field.
- **INV-4 — Load error:** IF the order detail load fails, THEN the sheet shall show "Can't load order." with a Retry button.
- **INV-3 — Route scope:** The order detail Cubit shall be provided in the `/orders/:orderId` route builder and closed when the sheet closes.
- **OKR-1 — Tests:** `flutter test` shall pass with `bloc_test` cases for detail load, load failure, an empty remark and an added remark.

## Invariants & Boundaries

- Binding invariants: `INV-2` (Figma), `INV-3` (Layering), `INV-4` (Failures)
- Must not change: Order History and Invoice History tabs stay unbuilt and never appear empty.
- Out of this story: Track order in the kebab menu (epic-tracking), Firestore persistence (story 5, cut 4).
- Cut 4 fallback: an added remark stays for the session and is lost on restart.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E03-REQ-03 | Tap order CF0003034 | Sheet with summary; General Remark shows three remarks newest first | Emulator run against the mock |
| E03-REQ-04 | Add "Customer asked for evening delivery" | Remark on top with merchant name and time; field cleared | Emulator run; `bloc_test` |
| Empty | Submit an empty remark | "Write a remark first." | Widget test |
| Status chip | Set `orderStatus/CF0003034` to Delivered, open the order | Sheet chip says Delivered | Emulator run; unit test |
| Back | Android back with the sheet open | Sheet closes; list still shown | Emulator run |
| Load error | Fake repository returns `Err(notFound)` | "Can't load order." with Retry | `bloc_test` |

Verify: Tapping order CF0003034 opens the sheet; General Remark shows three remarks newest first; adding "Customer asked for evening delivery" puts it on top with the merchant's name and the time.

## References

- parent — _bmad-output/initiative-order-shipping-insights/tickets/epic-orders/epic-orders.md, section Requirements
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md, sections Components (detail sheet, timeline, tag chip)
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#information-architecture
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#component-patterns
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#key-flows
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#interaction-primitives
- architecture — _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md (AD-1, AD-4)

## Notes

- Decision: 2026-12-12, user confirmed (memlog). Remarks are 1 to 500 characters.
- Skills: flutter-setup-declarative-routing, flutter-implement-json-serialization, dart-add-unit-test, flutter-add-widget-test, dart-run-static-analysis. Run `dart-run-static-analysis` before the PR.
- Spine wins over skill: `flutter-implement-json-serialization` leans on freezed or code generation; this project uses hand-written `fromJson` and `toJson` (spine conventions table).
