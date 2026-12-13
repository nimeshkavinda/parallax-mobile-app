---
name: Curfox Merchant (demo)
status: final
updated: 2026-12-11
sources:
  - ../initiative-order-shipping-insights.md
  - ../../notes/2026-12-11-parallax-selection-test-brief.md
  - Figma YCKFjJZBGxBt7CcfFiVHRj page 0:1 (exports in figma/, gitignored)
---

# Curfox Merchant: experience spine

## Foundation

A single-surface phone app built with Flutter. Android is the demo platform, and iOS must build ([initiative](../initiative-order-shipping-insights.md), Boundaries). Material 3 is the base UI system, and `fl_chart` is the only chart package. Visual tokens live in [DESIGN.md](DESIGN.md). This file covers behavior. When a Figma frame and these two files disagree, these files win, because they record the decisions made since the Figma was drawn.

Figma frames and their local exports:

| Frame | Node | Export in `figma/` | Covers |
| --- | --- | --- | --- |
| Login 12 | `240:3192` | `login.png`, `board-login-palette.png` | E01 login, palette board |
| Forgot password dialog | on the Login 12 board | `forgot-password.png` | stretch |
| Dashboard 4 | `17:1045` | `dashboard.png` | E02 |
| Dashboard 6 | `22:1519` | `status-statistics.png`, `board-status-legend.png` | E02 status statistics |
| Merchant Orders 8 | `240:3236` | `merchant-orders-8.png` | E03 status grid |
| Merchant Orders 3 | `98:1952` | `merchant-orders-3.png` | E03 list by status, Excel |
| View Order Details | `187:2729` | `view-order-details.png` | E03 order summary |
| View Order Details 5 | `187:2766` | `view-order-details-5.png` | Order History tab (stretch) |
| View Order Details 6 | `187:2807` | `order-invoice-history.png` | Invoice History tab (stretch) |
| View Order Details 7 | `187:2842` | `order-general-remarks.png` | E03 remarks |

Not in the Figma, specified here from its patterns: the splash screen, the drawer, the add-remark form, the tracking map and the error states.

## Information Architecture

| Surface | Reached from | Purpose | Req |
| --- | --- | --- | --- |
| Splash | App launch | Brand slot logo while the session restores | E01-REQ-01 |
| Login | Splash, when there is no session | Email and password | E01-REQ-02 to 04 |
| Dashboard | Login success, drawer | Order, finance and status statistics cards | E02-REQ-01 to 03 |
| Status Statistics | Dashboard "show details" | One accordion per status, with counts, charge and ratio | E02-REQ-03 |
| My Orders | Drawer | 2-column grid of status tiles with counts | E03-REQ-01 |
| Order list | Status tile tap | Orders for one status, with Excel download | E03-REQ-01, 02 |
| Order detail sheet | Order row tap, or a push notification tap | Summary timeline, then tabs | E03-REQ-03 |
| Add remark | Plus button on the General Remark tab | Remark text, then submit | E03-REQ-04 |
| Track order | Order row kebab menu, "Track order" | Map with the route and current position | E04-REQ-01 |
| Notifications | Bell in the app bar | Status-change pushes received on this device, newest first. Each row opens its order's detail sheet | E05-REQ-01 |
| Drawer | Hamburger | Brand slot, merchant name, Dashboard, My Orders, Log out | none |

```mermaid
flowchart LR
  Splash -->|session| Dashboard
  Splash -->|no session| Login --> Dashboard
  Dashboard -->|show details| StatusStats[Status Statistics]
  Drawer --> Dashboard
  Drawer --> MyOrders[My Orders grid]
  MyOrders --> OrderList[Order list]
  OrderList -->|row tap| Sheet[Order detail sheet]
  OrderList -->|kebab: Track order| Map[Track order]
  Sheet -->|General Remark +| AddRemark[Add remark]
  Push[Status push] -->|tap| Sheet
  Bell -->|tap| Notifs[Notifications] -->|row tap| Sheet
```

Rules:

- The drawer is the top-level navigation, and the hamburger is on every signed-in screen. There is no bottom tab bar, because the Figma has none.
- Screens push onto one stack, and the back header pops it. In React Native terms this is a drawer navigator wrapping a stack navigator. In Flutter it is a `go_router` shell route with a `Drawer`.
- The detail sheet is a full-height modal (`showModalBottomSheet` or a dialog route) that stacks only one level. Add remark replaces the sheet's content and does not open a second modal.
- The bell opens the Notifications list (user decision). It is a simple list of status-change pushes, stored on the device, and needs no extra backend.
- Order History and Invoice History tabs are stretch work. Until they are built, the sheet shows only the summary and General Remark. Stretch tabs never appear empty.
- Forgot password is stretch work. Until it is built, the "Forgot password?" link is hidden.

## Status Vocabulary

Status names come from the backend. Known names from the Figma, with badge and chip colors:

| Status | Badge color (Dashboard 6 legend) | Chip (Merchant Orders 3) |
| --- | --- | --- |
| Pickup Rider Assigned | `status-1` | neutral |
| Picked Up | `status-2` | neutral |
| Confirmed | `status-3` | confirmed |
| Delivered | `status-4` | delivered |
| Partially Delivered | `status-5` | delivered |
| Cancelled | `danger` | cancelled |
| Draft | `status-6` | neutral |
| Rescheduled | `status-8` | neutral |
| Failed To Deliver | `status-9` | cancelled |

The first six badges match Dashboard 6. The Figma has no colors for the last three, so the user chose unused legend colors for them. Any unknown status falls back to the neutral chip and `status-7`. Keep this mapping in one Dart map, never in widgets.

## Voice and Tone

UI copy is short, plain and specific, with no exclamation marks. Errors say what happened and what to do next. Figma labels are kept as drawn, except the "Frogot password?" typo, which becomes "Forgot password?". "Powerd by" in the footer is also a typo and becomes "Powered by".

| Do | Don't |
| --- | --- |
| "Wrong email or password." | "Login failed" |
| "Can't reach the server. Check your connection and try again." | "Error 500" |
| "Orders saved to Downloads as cancelled-orders.xlsx." | "Success!" |
| "No cancelled orders." | An empty white screen |
| "Order CFC0060300 is now Delivered." (push) | "Order update" |

## Component Patterns

Visual specs are in [DESIGN.md](DESIGN.md#components). This table is behavior only.

| Component | Behavior |
| --- | --- |
| Text field | Validates on submit, then live as you type. Email field uses the email keyboard. Password field is obscured, with a show/hide eye icon at the trailing end (not drawn in the Figma, added by user decision). |
| Primary button | Shows a spinner in place of the label while a request runs, and is disabled for that time, so it can't be tapped twice. |
| Remember me | Checked keeps the session across app restarts, unchecked clears it on exit. |
| Stat card | Read-only. Large numbers are shortened, for example 3.1k and 234.1k (DESIGN uses Figma values). Money is in LKR. |
| Status accordion | One item open at a time. The first item opens by default. "see more" loads the rest of the statuses into the same list. |
| Ratio ring | The `fl_chart` ring shows the same percentage as the text next to it. It doesn't animate when motion is reduced. |
| Status tile | Tap opens the order list for that status. "All Orders" opens the unfiltered list. |
| Order row | Tap opens the detail sheet. The kebab menu has View details, Track order and Add remark. |
| Excel download | The download icon in the back header exports the list currently shown. Show a progress snackbar, then a success snackbar with an "Open" action. |
| Detail sheet | The close X and a swipe down both dismiss it. The double chevron at the bottom of the summary scrolls to the tabs. |
| Timeline | Newest entry first. |
| Add remark | A multiline field and a primary "Add remark" button. Empty input is blocked. On success the new remark appears at the top of the timeline, and the field clears. |
| Track order map | A full-screen Google Map with the route drawn as a brand-blue polyline from origin to destination warehouse, and a marker at the current point. An info card at the bottom shows the order id, status chip and origin to destination cities. |
| Pull to refresh | On Dashboard, Status Statistics, My Orders and the order list. |

## State Patterns

| State | Where | Treatment |
| --- | --- | --- |
| Loading, first load | Any data screen | Skeleton cards in the shape of the real cards. No full-screen spinner after the splash. |
| Loading, refresh | Lists and dashboard | Pull-to-refresh indicator. Existing data stays visible. |
| Empty | Order list | Centered "No `{status}` orders." with the status badge icon. |
| Empty | Remarks tab | "No remarks yet." with the add button still visible. |
| Empty | Notifications | "No status updates yet." |
| Error, load | Any data screen | Inline card: "Can't load `{thing}`." plus a Retry button. The app never crashes and never shows a blank screen (INV-4). |
| Error, action | Login, add remark, Excel | Login errors show as text under the fields. Other actions show an error snackbar with Retry. |
| Validation | Login, add remark | "Enter your email.", "Enter a valid email.", "Enter your password.", "Write a remark first." |
| Offline | Any | The same as a load error, with the "Check your connection" message. Cached dashboard numbers stay visible with an "Offline" caption. |
| Session expired | Any | Go back to Login with the message "Your session ended. Sign in again." |
| Push permission denied | First run on Android 13 and later | The app works normally. A one-time snackbar says status alerts are off, with a Settings action. |
| Map unavailable | Track order | No API key, or no route data: show the info card with "Map unavailable for this order." |
| Storage permission or write fails | Excel | Error snackbar: "Couldn't save the file." plus Retry. |

## Interaction Primitives

- Tap to act. Swipe down closes the detail sheet. Pull to refresh on data screens.
- Tapping a push notification opens the app, or brings it to the front, on that order's detail sheet.
- Android back closes the sheet first, then pops the stack, then closes the drawer.
- **Banned:** onboarding carousels, splash screens longer than the session check needs, nested modals, and color as the only way to show a status. Chips always carry the status name.

## Accessibility Floor

No formal standard was requested. This is the basic floor:

- Every icon-only button (hamburger, bell, back, download, kebab, close) has a semantic label.
- Tap targets are at least 48dp, even when the icon is 24px.
- Layouts survive a system text scale of 1.3 without overflow. Stat values may wrap, and status tiles grow in height.
- Status is never shown by color alone.

## Key Flows

The protagonist is Nadeesha, a fictional owner of the "Iphone Store" merchant account (MC-0002, from the mock data). She ships through a courier that runs Curfox.

### Flow 1: morning check (E01, E02)

1. Nadeesha opens the app. The splash shows the brand slot logo.
2. No saved session, so Login opens. She types her email and password, ticks Remember me, and taps Log In.
3. The button shows a spinner, then the Dashboard opens with skeleton cards that fill in.
4. She reads Orders Count and Total Delivery Charge, then Finance Statistics.
5. She taps "show details" on Status Statistics. The accordion opens on Pickup Rider Assigned.
6. **Climax:** she sees 76 orders, LKR 50,371.50 in delivery charge and a 67% ring. Today's picture fits on one screen.

Failure: a wrong password shows "Wrong email or password." under the fields, and the email stays filled in. A network failure shows the connection message, and the button becomes active again.

### Flow 2: export cancelled orders (E03)

1. From the drawer she opens My Orders and taps the Cancelled tile.
2. The order list shows only cancelled orders, each with a red-brown chip.
3. She taps the download icon. A snackbar shows progress, then "Orders saved to Downloads as cancelled-orders.xlsx." with an Open action.
4. **Climax:** the file opens in her spreadsheet app with the same rows she saw.

Failure: if the list is empty, the download icon is disabled. If the save fails, she gets the "Couldn't save the file." snackbar with Retry.

### Flow 3: read and add a remark (E03)

1. In the order list she taps order CF0003034. The detail sheet opens on the summary timeline.
2. She scrolls to the tabs and opens General Remark. Three remarks show, newest first.
3. She taps the add button, types "Customer asked for evening delivery", and taps Add remark.
4. **Climax:** her remark appears at the top of the timeline with her name and the current time.

Failure: if the submit fails, her text stays in the field and a snackbar offers Retry.

### Flow 4: track an order (E04)

1. In the order list she opens the kebab on an order and taps Track order.
2. The map opens on the route from the origin warehouse (Nugegoda) to the destination warehouse (Colombo 01).
3. **Climax:** the marker shows where the parcel is now, and the card below shows its status.

Failure: with no route data, the card says "Map unavailable for this order." and back returns her to the list.

### Flow 5: status push (E05)

1. Someone changes an order's status to Delivered through the mock backend's status API (E05-REQ-02), from Postman.
2. Nadeesha's phone shows the push notification "Order CFC0060300 is now Delivered."
3. She taps it. The app opens on that order's detail sheet.
4. **Climax:** the order's chip says Delivered, and the counts update when she refreshes the lists. Later, the bell's Notifications list still shows the update.

Failure: if notifications are off, nothing appears on the phone, but the new status shows on the next refresh.
