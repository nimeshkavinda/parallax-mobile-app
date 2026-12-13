---
title: Track an order on a map
type: feature
ticket: '4.1'
created: '2026-12-13'
status: in-review
baseline_revision: '335b2993be9b7bfa4557128b38403c30ad199a75'
route: full
route_source: auto
risk: medium
review: quick
review_source: auto
lenses_ran: []
review_loop_iteration: 0
context: [_bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md, _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md]
---

<frozen-after-approval reason="Merchant tracking requirements">

## Intent

E04-REQ-01 and OKR-1 cover the trip from the order menu to a simulated parcel route. Reuse the Orders mock and keep the merchant's selected status visible.

## Boundaries and constraints

INV-2 requires the brand blue line and the order chip. INV-3 scopes the Cubit to the signed-in route. INV-4 distinguishes absent data from a failed request. INV-5 keeps the key in ignored Android properties. No GPS, map ID or changes to row taps.

## Acceptance criteria

- When a merchant selects Track order, open /orders/:orderId/track. Back restores the filtered list and closes the Cubit.
- Show the route between the two warehouses and fit all points above the card. Place the marker at the current point. Show the order ID, status and cities.
- When the route or key is absent, keep the card and show the unavailable message. On failure offer Retry.
- Verify the mock, state transitions and navigation without credentials. A person checks the native camera on Android.

</frozen-after-approval>

## Tasks

- [x] Add a route to the Postman Orders example and parse it in lib/features/tracking/data.
- [x] Load the selected route in lib/features/tracking/cubit and register the repository and signed-in route in lib/app.
- [x] Connect the menu in lib/features/orders/view/order_list_screen.dart and the map and card in lib/features/tracking/view.
- [x] Bind MAPS_API_KEY in android/app/build.gradle.kts and expose only its presence to Flutter.
- [x] Check test/features/tracking and test/app/router_test.dart, then run the project checks.

## Local verification

Flutter analysis passed with fatal infos. After integration with order details, 314 Flutter tests and 38 Functions tests passed. The Android debug build used `config/dev.example.json`.

The saved Orders example gives `CF0003034` a route from Nugegoda to Colombo 01. The tests checked every order, including the unavailable card for an order without a route. They also checked the marker, line color, camera bounds, retry and return to the filtered list.

## Device verification

On a Pixel 10 Pro emulator, the restricted Android key loaded Google Maps with the local Orders example. The blue route and marker fit above the CF0003034 card. Back returned to Confirmed. CFC0060300 showed the unavailable card.
