---
title: "Merchant reviews status updates in the notifications list"
type: feature
ticket: 3
created: 2026-12-13
status: built
baseline_revision: '0b1ea1493cfc4e56e74f4fd51d3097a120767307'
route: oneshot
route_source: pinned
risk: low
review: quick
review_source: pinned
lenses_ran: []
context:
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md
  - _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md
---

<frozen-after-approval>

## Intent

**Traces:** E05-REQ-01, INV-3, INV-4, OKR-1

Merchants need to find status updates after dismissing Android alerts. Save the latest 50 on this device, newest first. Show the unread count on the signed-in bell. Opening Notifications clears the count. Each row shows a message and time and opens the existing order sheet. An empty inbox says "No status updates yet."

</frozen-after-approval>

## Implementation notes

The request restores the dropped list and specifies a single agent. Keep the Function payload and tray tap routing unchanged. Use the existing inbox cache key so logout removes history.

The app saves foreground deliveries, background callbacks and launch or background taps. FCM message IDs prevent duplicate rows. The signed-in shell and tracking screen share the bell. The unread count can exceed 50 because the limit applies to history.

## Verification

After updating the branch to develop at 09903cab8de7e42cfbdd465d1488829fa0e40f72, Flutter analysis with fatal infos passed. All 360 Flutter tests and 51 Functions tests passed. Review covered the local diff without a separate reviewer. Live Android delivery remains unverified. A dismissed alert can be missing if Android never calls the background handler.
