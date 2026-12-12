---
id: 2
type: story
title: "Merchant gets a status push that opens the order"
parent: epic-status-push
covers: [E05-REQ-01]
okrs: [OKR-1]
invariants: [INV-3, INV-4]
context: [_bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md]
after: [1, '1.3', '3.4']
refined: true
hitl: false
risk: high
---

# Merchant gets a status push that opens the order

## Description

A status write in Firestore triggers a push to the merchant's topic, and tapping it opens that order's detail sheet from any app state, through Login when signed out. This is the demo's climax (EXPERIENCE Flow 5).

## Requirements

- **E05-REQ-01 — Trigger:** `sendStatusPush` shall run on `onDocumentWritten("orderStatus/{orderId}")`, including the first write.
- **E05-REQ-01 — Skip unchanged:** IF the written status equals the previous status, THEN `sendStatusPush` shall send nothing.
- **E05-REQ-01 — Topic:** `sendStatusPush` shall send to the topic `merchant-<merchantId>`.
- **E05-REQ-01 — Notification:** The push shall carry the title "Order status updated" and the body "Order `<orderId>` is now `<status>`."
- **E05-REQ-01 — Data:** The push shall carry the data `{type: "order_status", orderId, status, merchantId}`.
- **AD-7 — Subscribe:** WHEN login succeeds or the splash restores a session, `PushService` shall subscribe to `merchant-<merchantId>`.
- **AD-7 — Unsubscribe:** WHEN the merchant logs out, `PushService` shall unsubscribe from `merchant-<merchantId>`.
- **AD-8 — Permission:** WHEN the merchant first signs in on Android 13 or later, `PushService` shall request the notification permission.
- **AD-8 — Permission denied:** IF the merchant denies the permission, THEN the app shall show a one-time snackbar saying status alerts are off, with a Settings action.
- **E05-REQ-01 — Foreground:** WHEN a push arrives in the foreground, `PushService` shall show it with `flutter_local_notifications`.
- **AD-8 — Tap routing:** WHEN the merchant taps a push from the foreground, background or a killed app, `PushService` shall route to `/orders/<orderId>`.
- **AD-8 — Signed out:** IF the merchant taps a push while signed out, THEN the router shall open Login, then `/orders/<orderId>` after login succeeds.
- **INV-4 — Subscribe failure:** IF the topic subscribe fails, THEN `PushService` shall log the failure and leave the session signed in.
- **INV-4 — Send failure:** IF the FCM send fails, THEN `sendStatusPush` shall log the failure.
- **E05-REQ-01 — Deleted doc:** IF an `orderStatus` document is deleted, THEN `sendStatusPush` shall send nothing.
- **INV-3 — One owner:** `PushService` shall be the only code that listens to Firebase Messaging.
- **OKR-1 — Function tests:** The Functions tests shall pass for the payload shape and for skipping an unchanged status.
- **OKR-1 — App tests:** `flutter test` shall pass with tests of tap routing, including the signed-out case.

## Invariants & Boundaries

- Binding invariants: `INV-3` (Layering), `INV-4` (Failures)
- Must not change: epic-orders story 4's detail sheet; a push tap opens the same sheet.
- Out of this story: saving pushes to the Notifications list (story 3, cut 3).
- Non-goal: iOS push.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E05-REQ-01 | Postman sets CFC0060300 to Delivered, app in background | "Order CFC0060300 is now Delivered." on the emulator | Emulator run |
| Foreground | Same, app open | Local notification shown | Emulator run |
| Cold tap | Kill the app, send, tap | App opens on that order's sheet with the Delivered chip | Emulator run |
| Signed out | Log out, send, tap | Login, then that order's sheet after login | Emulator run; router test |
| Skip unchanged | Write the same status twice | One push | Functions test |
| Permission denied | Deny on Android 13 | One-time snackbar with Settings | Emulator run |

Verify: A Postman status change to Delivered shows "Order CFC0060300 is now Delivered." on the emulator, and tapping it from a killed app opens that order's detail sheet with the Delivered chip.

## References

- parent — _bmad-output/initiative-order-shipping-insights/tickets/epic-status-push/epic-status-push.md, section Requirements
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#key-flows
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#state-patterns
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#interaction-primitives
- architecture — _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md (AD-7, AD-8, section Design paradigm and boundaries)
- architecture — _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-1-blaze-and-status-function.md

## Notes

- Decision: 2026-12-12, agreed with the user before slicing. A push tap while signed out goes to Login, then on to that order.
- Decision: 2026-12-12, user confirmed (memlog). Foreground pushes show with `flutter_local_notifications`; the trigger is `onDocumentWritten`.
- High risk: beyond the criteria, rehearse Flow 5 end to end on the emulator from a cold start before submission.
- Skills: firebase-basics, flutter-setup-declarative-routing, dart-add-unit-test, dart-run-static-analysis. Run `dart-run-static-analysis` before the PR.
