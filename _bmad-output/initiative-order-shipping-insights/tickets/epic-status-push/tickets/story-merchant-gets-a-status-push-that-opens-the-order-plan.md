---
title: "Merchant gets a status push that opens the order"
type: feature
ticket: '2'
created: '2026-12-13'
status: built
baseline_revision: '82e72b4'
route: full
route_source: auto
risk: high
review: self
review_source: single-agent run, no reviewer agents
lenses_ran: []
review_loop_iteration: 0
followup_review_recommended: true
context:
  - _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md
  - AGENTS.md
warnings:
  - Built in parallel with the order detail sheet. The push tap routes to `/orders/<orderId>` by that work's contract; until it merges, that path shows the fallback screen.
  - The ticket's "log out, send, tap" check conflicts with unsubscribe on logout, which stops that push arriving. The signed-out path still applies to a push received before logout or after a killed memory-only session, and the routing tests cover it.
  - Topics follow the merchant ID, so any device that knows an ID can subscribe, and an unsubscribe that fails offline leaves the old topic on the device. Both are demo limits for the README.
  - No emulator run yet. The run-through of Flow 5 waits for the detail sheet, a deploy and the user's Postman call.
deferred:
  - Saving pushes to the Notifications list (cut).
---

<intent-contract>

## Intent

**Traces:** E05-REQ-01, AD-7, AD-8, AD-12, INV-3, INV-4, OKR-1

**Problem:** A status written by the status API reaches Firestore, but nothing tells the merchant.

**Approach:** A Firestore trigger `sendStatusPush` (asia-south1) with a pure, unit-tested handler sends the push to `merchant-<merchantId>`. In the app, one `PushService` in `lib/core/push/` owns Firebase Messaging: topic subscribe and unsubscribe (called from `SessionCubit`), the one-time Android 13 permission prompt, foreground display with `flutter_local_notifications`, and every tap path. Taps go through `OrderLinks`, which opens `/orders/<orderId>` when signed in and holds it through Login when signed out.

## Boundaries & Constraints

**Always:** Topic and payload match AD-7 exactly and are tested on both sides. Push failures are logged, never thrown, and never sign the merchant out. Without Firebase every PushService call is a no-op. No views import Firebase.

**Never:** No substitute detail screen; `/orders/:orderId` belongs to the order detail work. No Notifications list. No deploys, real sends, cloud changes or device runs from this branch. The emulator logs the message instead of calling FCM.

</intent-contract>

## Evidence

- `functions`: `npm ci`, `npm test`: 49 tests pass, 11 of them new for the trigger (payload shape, first write, unchanged status, delete, invalid docs, failed send).
- Local emulator, project `demo-parallax-push`: writes Cancelled, Delivered, Delivered, then a delete. Two pushes logged with the exact message, then "No push" twice.
- `flutter analyze --fatal-infos`: clean. `flutter test`: all pass, including tap routing through the real app (signed in, signed out then login, after logout, cold launch remembered and signed out, hold ends after use) and the permission snackbar.
- `flutter build apk --debug`: builds; the APK declares `POST_NOTIFICATIONS`. `compileSdk` is 37 because `flutter_local_notifications` 23 requires it.
- gitleaks 8.30.0 on the staged change: no leaks.

## Open for the run-through

Deploy both Functions, then on the emulator: background push text, foreground notification, cold tap to the Delivered chip, signed-out tap through Login, and the denied-permission snackbar.
