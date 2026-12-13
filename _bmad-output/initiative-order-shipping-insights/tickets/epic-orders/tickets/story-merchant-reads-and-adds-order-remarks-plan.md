---
title: Merchant reads and adds order remarks
type: feature
ticket: 4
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
context: [AGENTS.md, .claude/skills/flutter-setup-declarative-routing/SKILL.md, .claude/skills/flutter-implement-json-serialization/SKILL.md, .claude/skills/dart-add-unit-test/SKILL.md, .claude/skills/flutter-add-widget-test/SKILL.md, .claude/skills/dart-run-static-analysis/SKILL.md, _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md, _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md, _bmad-output/initiative-order-shipping-insights/tickets/epic-orders/tickets/story-merchant-reads-and-adds-order-remarks.md]
warnings: [oversized]
deferred: []
---

<intent-contract>

## Intent

**Traces:** E03-REQ-03, E03-REQ-04, INV-2, INV-3, INV-4, OKR-1

**Problem:** Order rows do nothing. Merchants cannot see an order's summary or remarks, or add a remark.

**Approach:** Add the `/orders/:orderId` route as a full-height modal sheet over the shell, backed by a route-scoped `OrderDetailCubit` and an `OrdersRepository.fetchOrder` that applies the live status and the session's added remarks. Rows open it by tap or kebab menu.

## Boundaries & Constraints

**Always:** INV-2 follows View Order Details and View Order Details 7 (sheet card radius 16, inset 12 over the scrim, cyan timeline dots and line, accent tab indicator, red tag chip). INV-3 keeps validation, merging and ordering out of widgets. INV-4 shows "Can't load order." with Retry on load failure. Remarks are 1 to 500 characters. Icon-only buttons carry semantic labels. `/orders/:orderId` stays a deep-linkable path so a push tap can open it later.

**Never:** Order History or Invoice History tabs, Track order in the kebab (4.1), Firestore remark writes or rules (3.5), client status writes, push handling (5.2), live Postman or Firebase changes, a second modal for the add form.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| E03-REQ-03 | Open | Tap row CF0003034 | Sheet shows summary, status chip, General Remark tab with three remarks newest first, each with author and time | No error expected |
| E03-REQ-03 | Live status | `orderStatus/CF0003034` says Delivered | Sheet chip says Delivered | Status read failure keeps the mock status |
| E03-REQ-03 | No remarks | Order with an empty `remarks` list | "No remarks yet." and the add button | No error expected |
| E03-REQ-04 | Add | Submit "Customer asked for evening delivery" | Remark on top with the merchant name and current time; field cleared | No error expected |
| E03-REQ-04 | Empty | Submit blank or spaces only | "Write a remark first.", nothing added | Field keeps focus |
| E03-REQ-04 | Too long | 501 characters | Field stops at 500 characters | No error expected |
| E03-REQ-04 | Kebab add | Kebab, Add remark | Sheet opens on the add form | No error expected |
| INV-4 | Load error | Repository returns `Err(NotFoundFailure())` | "Can't load order." with Retry; Retry reloads | No crash |
| INV-3 | Route scope | Sheet closes by X, swipe or back | Cubit closes; list still shown | No error expected |

</intent-contract>

## Code Map

- `lib/app/router.dart` -- add `GoRoute(path: ':orderId')` under `/orders`, after `status/:status`, with a `pageBuilder` returning a `Page` that creates a `ModalBottomSheetRoute` (scroll-controlled, drag enabled, scrim barrier, transparent background). Its builder holds the `BlocProvider<OrderDetailCubit>`. Widen `sessionRedirect` so any `/orders/...` path needs a session. The shell navigator keeps the app bar visible behind the scrim, as Figma draws.
- `lib/app/app_routes.dart` -- add `orderDetail(String id, {bool addRemark = false})`; add-remark uses query `?remark=new`.
- `lib/features/orders/data/orders_repository.dart` -- reuse `_liveStatuses` for one ID in `fetchOrder(id)`; keep `fetchOrders` unchanged. Hold added remarks in an in-memory map keyed by order ID for the app's lifetime; `addRemark` returns `Result<Remark>`.
- `lib/features/orders/view/order_list_screen.dart` `_OrderRow` -- add `InkWell` tap and a `PopupMenuButton` kebab (tooltip "Order actions") with View details and Add remark. Use `context.push`.
- `lib/features/auth/cubit/session_state.dart` -- `SessionSignedIn.merchant.name` is the remark author; read `SessionCubit` in the route builder.
- `lib/app/theme/app_colors.dart` -- add `accent #42BFEC`, `scrim #CDD4D9`, `tagBg #FEEAEA`, `tagInk #B42323` with `copyWith` and `lerp`.
- `lib/features/orders/data/order_status.dart` -- `OrderStatus.of(name).chip` plus `chipBackground`/`chipInk` style the sheet chip, same as rows.
- `lib/features/dashboard/view/dashboard_error_card.dart` and `lib/core/errors/failure_message.dart` -- reuse for the load error with `thing: 'order'`.
- `lib/core/widgets/gradient_button.dart` -- primary "Add remark" button.
- `assets/images/` -- copy `icon-order-receipt.png` from the original clone's `figma/assets/` (`/Users/nimesh/Documents/Assignments/parallax-mobile-app/figma/assets/`).
- `postman/` -- collection and README; tests use `test/helpers/` fakes and `mocktail`.

## Tasks & Acceptance

**Execution:**
- [x] `postman/parallax-mock.postman_collection.json`, `postman/README.md` -- add `GET /orders/CF0003034` (three remarks) and `GET /orders/CFC0060300` (no remarks, Cancelled, the push demo order) -- mock detail data.
- [x] `lib/features/orders/data/order_detail.dart`, `remark.dart` -- hand-written `fromJson`/`toJson`, Equatable -- models.
- [x] `lib/features/orders/data/orders_repository.dart` -- `fetchOrder`, `addRemark`, merge newest first -- overlay.
- [x] `lib/features/orders/cubit/order_detail_cubit.dart`, `order_detail_state.dart`, `remark_validators.dart` -- load, retry, compose, add -- logic outside widgets.
- [x] `lib/features/orders/view/order_detail_sheet.dart` (library doc), plus small private widgets -- summary, chevron, tab, remarks timeline, add form -- UI.
- [x] `lib/app/router.dart`, `app_routes.dart`, `order_list_screen.dart`, `app_colors.dart`, `assets/images/icon-order-receipt.png` -- wiring.
- [x] `test/features/orders/` and `test/app/router_test.dart` -- `bloc_test` for load, load failure, empty remark, added remark; repository parsing and merge; widget tests for empty copy, add flow, error and Retry, kebab, close; router test that back closes the sheet and the list remains.

**Acceptance Criteria:**
- E03-REQ-03: WHEN the merchant taps the double chevron, the sheet shall scroll the General Remark tab into view.
- E03-REQ-03: The sheet shall show only the General Remark tab.
- E03-REQ-04: WHEN a remark is added and the sheet is closed and reopened in the same app run, the remark shall still be on top.
- INV-2: The kebab button and close X shall expose the labels "Order actions" and "Close".
- OKR-1: `flutter analyze --fatal-infos` and `flutter test` shall pass.

## Implementation Notes

- Summary blocks got their own model file, `order_summary_block.dart`, to keep one public class per file.
- `OrderDetailLoaded` also carries `addFailure`, so a failed add keeps the text and shows a snackbar with Retry (EXPERIENCE Flow 3 failure). The in-memory add cannot fail today.
- `remark_validators.dart` also rejects over 500 characters, for callers other than the length-capped field.
- `context.push` leaves `routerDelegate.currentConfiguration.uri` on the list path (go_router default); router tests assert the sheet's own `GoRouterState` instead.
- An existing collection test matched the Orders folder with exactly one request; it now picks `GET /orders` from the list.
- Not run here: the emulator run-through against the live mock. The live Postman mock still needs the two new examples pushed (see `postman/README.md`).
- After the commit, a security review found added remarks outliving a logout, so the next merchant on the device would see them. `OrdersRepository.clearAddedRemarks` now runs when the session signs out, with a repository test.

## Plan Change Log

## Review Triage Log

### 2026-12-13 — Review pass
- verdicts: 6 findings — high 0, medium 1, low 3, false 2, maybe-false 0
- findings:
  - `[false]` `[reject]` Summary not ordered newest first — the story's Figma reference (View Order Details) draws the summary as order, merchant and customer sections with no dates, and INV-2 binds that layout; "newest first" applies to the dated remark timeline, which is sorted. Flagged to the user for confirmation in the run report.
  - `[medium]` `[patch]` A repeat add failure showed no snackbar because the equal state was dropped — `addRemark` now clears an earlier `addFailure` before the call; new `bloc_test` covers the repeat failure.
  - `[low]` `[patch]` Validator counted UTF-16 units while the field counts characters — `validateRemark` uses `characters.length`; new test with 500 and 501 emoji.
  - `[low]` `[patch]` Router comment claimed "status" is never read as an ID — comment corrected; a bare `/orders/status` fails as not found through the ID check.
  - `[low]` `[patch]` Planning-doc reference in `remark_validators.dart` library doc — removed.
  - `[false]` `[reject]` Emulator run not done — not a code defect; this run was told not to use a device, and the parent thread does the emulator check after merge.

## Design Notes

Detail JSON (mock and `fromJson`):

```json
{"id":"CF0003034","status":"Confirmed","cod":250.0,"weight":"1kg","createdAt":"2023-06-02T09:19:00Z",
 "summary":[{"title":"Merchant Details","lines":["Iphone Store","MC-0002","..."]},
            {"title":"Customer Details","lines":["Mr. John Deo","..."]}],
 "remarks":[{"author":"Mr. John Deo","text":"Stock sold out","tags":[],"readBy":1,"createdAt":"2023-06-08T14:58:00Z"}]}
```

The repository returns `NotFoundFailure` when the body's `id` differs from the requested one, since Postman may answer an unknown path with the nearest example. Use example.com emails and invented phone numbers. Format COD as `Rs. 250.00`; dates as local `dd/MM/yyyy HH:mm` with a small private helper, no new package. Empty `tags` shows the "No Specified Tags" chip. Added remarks use `readBy: 0` and no tags.

Summary order: the first timeline block is the order (receipt icon, ID chip, status chip, COD, weight, created on), then the `summary` blocks in mock order, as Figma draws them. "Newest first" applies to remarks, which are sorted by `createdAt` descending after merging.

State: sealed `OrderDetailLoading | OrderDetailFailure(failure) | OrderDetailLoaded(detail, composing, remarkError, addedCount)`. `addedCount` lets the view clear the field and scroll to the tabs. Clock is injectable. The form replaces the sheet body; its header has a back chevron that returns to the details.

## Verification

**Commands:**
- `flutter analyze --fatal-infos` -- expected: no issues
- `flutter test` -- expected: all pass
- `git diff --check` -- expected: clean


## Auto Run Result

Status: built

Order rows open `/orders/:orderId` as a full-height sheet over the shell (tap, or kebab View details); kebab Add remark opens it on the form. The sheet shows the order block with the live status chip, merchant and customer blocks, a double chevron to the tabs, only the General Remark tab, and remarks newest first on a cyan timeline. Added remarks stay in `OrdersRepository` memory for the app run. Load failure shows "Can't load order." with Retry.

Files: models (`order_detail.dart`, `order_summary_block.dart`, `remark.dart`), `orders_repository.dart` (`fetchOrder`, `addRemark`), the detail Cubit, state and validators, `order_detail_sheet.dart`, router and routes, row kebab, four theme colors, the receipt icon, two Postman examples, and tests.

Review: 4 patches (1 medium, 3 low), 0 deferred, 2 rejected as above. Follow-up review: false (one medium patched, covered by a new test).

Verification: `flutter analyze --fatal-infos` clean, `flutter test` 289 passed, `git diff --check` clean.

Residual risks: the live Postman mock lacks the two detail examples until the user syncs it; no emulator run yet; swipe down starts only from the sheet header; the summary ordering reading needs the user's confirmation.
