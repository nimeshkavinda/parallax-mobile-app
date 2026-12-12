---
id: 1
type: story
title: "Status API changes an order's status"
parent: epic-status-push
covers: [E05-REQ-02]
okrs: [OKR-1]
invariants: [INV-5]
context: [_bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-1-blaze-and-status-function.md, _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md]
after: ["1.3", "2.2", "3.1"]
refined: true
hitl: true
risk: high
---

# Status API changes an order's status

## Description

A Postman request with the API key calls the `updateOrderStatus` Cloud Function, which writes the order's live status to Firestore, where epic-orders story 1's overlay picks it up. A person sets the secret and deploys.

## Requirements

- **E05-REQ-02 — Function:** `functions/` shall hold a TypeScript HTTPS Cloud Function `updateOrderStatus` that accepts a POST body `{orderId, merchantId, status}`.
- **E05-REQ-02 — Key compare:** `updateOrderStatus` shall compare the `x-api-key` header with the `STATUS_API_KEY` secret using `crypto.timingSafeEqual`.
- **E05-REQ-02 — Length mismatch:** IF the key and the secret differ in length, THEN `updateOrderStatus` shall return 401 without calling `timingSafeEqual`.
- **E05-REQ-02 — Fail closed:** IF `STATUS_API_KEY` is missing or empty, THEN `updateOrderStatus` shall return 401.
- **E05-REQ-02 — Wrong key:** IF `x-api-key` is missing or wrong, THEN `updateOrderStatus` shall return 401 with `{error: {code, message}}`.
- **E05-REQ-02 — Bad body:** IF orderId, merchantId or status is missing, THEN `updateOrderStatus` shall return 400 with `{error: {code, message}}`.
- **AD-11 — Bad status:** IF the status is not one of the nine names, THEN `updateOrderStatus` shall return 400 with `{error: {code, message}}`.
- **E05-REQ-02 — Write:** WHEN the request passes every check, `updateOrderStatus` shall set `orderStatus/{orderId}` to status, merchantId and updatedAt.
- **E05-REQ-02 — Response:** WHEN the write succeeds, `updateOrderStatus` shall return 200 with orderId, status and updatedAt.
- **E05-REQ-02 — Write failure:** IF the Firestore write fails, THEN `updateOrderStatus` shall return 500 with `{error: {code, message}}`.
- **AD-11 — Mirror:** `functions/src/statuses.ts` shall hold the same nine status names as the app's `OrderStatus` map.
- **AD-11 — Mirror test:** The Functions tests shall assert `statuses.ts` holds exactly the nine EXPERIENCE status names.
- **E05-REQ-02 — Postman request:** The collection shall hold the status change request, reading the Function URL and key from environment variables.
- **INV-5 — Environment example:** The repository shall commit `postman/environment.example` with placeholder values.
- **INV-5 — Environment ignored:** `.gitignore` shall list the real Postman environment file, `postman/parallax.postman_environment.json`.
- **OKR-1 — Tests:** The Functions tests shall pass for 401 on a missing secret, a missing key, a wrong key and a length mismatch.
- **OKR-1 — Status tests:** The Functions tests shall pass for 400 on a missing field and on an unknown status.

## Invariants & Boundaries

- Binding invariants: `INV-5` (Secrets)
- Must not change: the app never writes `orderStatus`.
- Known limit: the Function trusts the caller's merchantId behind the key (AD-6); the README story names it.
- Out of this story: the push trigger (story 2).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E05-REQ-02 | Postman request, valid key, a mock order ID, status Delivered | 200; `orderStatus/<id>` set; app chip Delivered on refresh | Postman, console, emulator |
| Wrong key | Key "wrong" | 401 error body | Functions test; Postman |
| No secret | Secret unset in the test env | 401 | Functions test |
| Bad status | Status "Lost" | 400 error body | Functions test; Postman |
| INV-5 | `git status` after creating the real environment file | Not listed | CLI |

Verify: The Postman request with the key sets a mock order to Delivered and returns 200, and the app's order list shows the Delivered chip on refresh; the same request with a wrong key returns 401.

## References

- parent — _bmad-output/initiative-order-shipping-insights/tickets/epic-status-push/epic-status-push.md, section Requirements
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#status-vocabulary
- architecture — _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md (AD-6, AD-10, AD-11, section Consistency conventions)
- architecture — _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-1-blaze-and-status-function.md

## Notes

- The person steps: run `firebase functions:secrets:set STATUS_API_KEY`, put the same key in the gitignored Postman environment, and confirm the Node runtime at `firebase init functions`.
- Decision: 2026-12-12, agreed with the user before slicing. The Function compares `x-api-key` with `crypto.timingSafeEqual`.
- High risk: beyond the criteria, call the deployed Function with no key and with a wrong key from Postman, not only in tests.
- Skills: firebase-basics, firebase-firestore, dart-run-static-analysis. Run `dart-run-static-analysis` before the PR.
