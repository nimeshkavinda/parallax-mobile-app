---
id: 5
type: story
title: "Added remarks persist in Firestore"
parent: epic-orders
covers: [E03-REQ-03, E03-REQ-04]
okrs: [OKR-1]
invariants: [INV-4, INV-5]
context: [_bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-2-mock-with-firestore-overlay.md]
after: [4]
refined: true
hitl: false
risk: low
---

# Added remarks persist in Firestore

## Description

Added remarks are written to Firestore and merged with the mock remarks, so they survive a restart. This is cut order 4: dropping it leaves story 4's session-only remarks.

## Requirements

- **E03-REQ-04 — Write:** WHEN the merchant submits a valid remark, `OrdersRepository` shall write it to `orders/{orderId}/remarks` with text, author and createdAt.
- **E03-REQ-03 — Merge:** WHEN `OrdersRepository` loads an order's remarks, it shall merge Firestore remarks with the mock remarks, newest first.
- **E03-REQ-04 — Write failure:** IF the remark write fails, THEN the form shall keep the text and show an error snackbar with Retry.
- **E03-REQ-03 — Read failure:** IF the Firestore remarks read fails, THEN `OrdersRepository` shall return the mock remarks and log the failure.
- **AD-5 — Remarks rule:** `firestore.rules` shall allow creating a remark only for signed-in clients, with text of 1 to 500 characters and author and createdAt present.
- **AD-5 — No edits:** `firestore.rules` shall deny updating or deleting a remark.
- **OKR-1 — Merge test:** `flutter test` shall pass with a plain unit test showing Firestore and mock remarks merge newest first.
- **OKR-1 — Cubit test:** `flutter test` shall pass with a `bloc_test` case for a failed remark write keeping the text.

## Invariants & Boundaries

- Binding invariants: `INV-4` (Failures), `INV-5` (Secrets)
- Must not change: story 4's form, copy and timeline order.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| Persist | Add a remark, kill and relaunch, reopen the order | Remark still on top | Emulator run |
| Merge | Firestore remark newer than the mock ones | Firestore remark first | Unit test |
| Write failure | Network off, submit | Text kept; snackbar with Retry | Emulator run; `bloc_test` |
| Rules | Create a 501-character remark, or update one | Denied | Rules emulator test or console Rules Playground |

Verify: A remark added on the emulator, then the app killed and relaunched, still shows at the top of that order's remarks.

## References

- parent — _bmad-output/initiative-order-shipping-insights/tickets/epic-orders/epic-orders.md, section Requirements
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#state-patterns
- architecture — _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md (AD-4, AD-5, section Cut order)
- architecture — _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-2-mock-with-firestore-overlay.md

## Notes

- Skills: firebase-firestore, firestore-rules-creation, dart-add-unit-test, dart-run-static-analysis. Run `dart-run-static-analysis` before the PR.
