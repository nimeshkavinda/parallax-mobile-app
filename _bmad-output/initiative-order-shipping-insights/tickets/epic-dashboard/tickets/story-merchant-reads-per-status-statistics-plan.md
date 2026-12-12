---
title: 'Merchant reads per-status statistics'
type: feature
ticket: 2
created: '2026-12-13'
status: built
baseline_revision: '9558eb359889ef36319a4db35aac1f9671101c64'
route: full
route_source: auto
risk: low
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
  - AGENTS.md
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md
  - _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md
  - figma/status-statistics.png
  - figma/board-status-legend.png
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** E02-REQ-03, INV-2, INV-3, INV-4, OKR-1

**Problem:** "show details" opens a placeholder. The brief's status statistics need per-status detail, and later epics need one status vocabulary map.

**Approach:** Add the one `OrderStatus` map, a route-scoped `StatusStatisticsCubit` over a repository that reads `GET /dashboard/status` page by page from the mock, and a Dashboard 6 screen: back header, accordion with ratio ring, "see more", skeleton, error and refresh.

## Boundaries & Constraints

**Always:** INV-2 the screen follows Dashboard 6 (accordion radius 8 with card shadow, inner tiles radius 16 on the tint surface, 40px round badges, soft-link "see more", footer). INV-2 every badge sits beside its status name. INV-3 logic in the Cubit and repository only; the view reads state. INV-4 a failed load shows "Can't load status statistics." with Retry. The nine names, badge colors and chip styles live only in `OrderStatus`. Numbers and ratios are shown as the mock gives them.

**Decisions (user, 2026-12-13):** The open item's money tile is titled "Delivery Charge (LKR)" and the value is drawn as in the Figma ("50371.50"), the same rule as the dashboard. "see more" requests the next mock page: `GET /dashboard/status` returns the first six statuses and `hasMore: true`; `GET /dashboard/status?page=2` returns the other three and `hasMore: false`.

**Never:** Change story 1's dashboard cards. Write `functions/src/statuses.ts` (epic-status-push story 1). Use the map for order chips on screens that do not exist yet (epic-orders 3.1). Cache status statistics offline.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| E02-REQ-03 | Open | Tap "show details" | Six items; first open: Pickup Rider Assigned, 76, 50371.50, "Ratio : 67%", 67% ring | No error expected |
| E02-REQ-03 | One open | Open the second item | First item closes, second opens | No error expected |
| E02-REQ-03 | See more | Tap "see more" | Draft, Rescheduled, Failed To Deliver appended; "see more" hidden | Failure keeps the six, shows an error snackbar with Retry |
| E02-REQ-03 | Reduced motion | `MediaQuery.disableAnimations` | Ring drawn at its final value, no animation | No error expected |
| AD-11 | Names | The `OrderStatus` map | Exactly the nine EXPERIENCE names | Unit test |
| AD-11 | Unknown | Status "Lost" | Neutral chip, `status-7` badge | Unit test |
| INV-4 | First load | Load in flight | Skeleton accordion items | No error expected |
| INV-4 | Refresh | Pull while loaded | Items stay until page 1 returns, then the list resets to page 1 | Failed refresh keeps the items, shows an error snackbar |
| INV-4 | Load error | Repository returns `Err(server)` | "Can't load status statistics." and Retry | Retry reloads |
| OKR-1 | Tests | `flutter test` | bloc_test: load success, load failure, see more success and failure, refresh | Must pass |

</frozen-after-approval>

## Code Map

- `lib/core/network/api_client.dart` -- `get(path)` exists; add an optional `queryParameters` argument for `page`.
- `lib/core/errors/failure_message.dart` -- `loadFailedMessage('status statistics')` gives the headline; `failureMessage(f, thing: ...)` the detail line. Reuse; add no copy elsewhere.
- `lib/features/dashboard/view/dashboard_error_card.dart` -- inline error card with Retry; generalize its `thing` if it hardcodes "dashboard", and reuse it.
- `lib/features/dashboard/view/compact_number.dart`, `stat_card.dart` -- not used for this screen's values (drawn unshortened).
- `lib/core/widgets/powered_by_footer.dart` -- reuse at the end of the list.
- `lib/app/router.dart` (line ~61) -- replace `StatusStatisticsPlaceholder` with `BlocProvider(create: StatusStatisticsCubit(...)..load(), child: StatusStatisticsScreen())`. Provide `StatusStatisticsRepository` where `DashboardRepository` is provided (`lib/app/app.dart`).
- `lib/app/shell/signed_in_shell.dart` -- `titleFor` returns '' for `/dashboard/status`: Dashboard 6 draws the title in the back header, not the app bar.
- `lib/app/theme/app_colors.dart` -- add `status1`..`status9`, `surfaceTint` and the chip pairs (`chipConfirmedBg/Ink`, `chipCancelledBg/Ink`, `chipDeliveredBg/Ink`, `chipNeutralBg/Ink`) from DESIGN tokens; keep `copyWith`/`lerp` in step.
- `figma/assets/icon-orders-count-down.png`, `icon-delivery-charge.png` -- copy to `assets/images/` for the two inner tiles.
- `postman/parallax-mock.postman_collection.json`, `postman/README.md` -- add the two `GET /dashboard/status` examples; sync with `scripts/wizard-postman.sh sync` (user runs it).
- `lib/features/dashboard/view/status_statistics_placeholder.dart` -- delete; move its tests to the new screen.
- `pubspec.yaml` -- add `fl_chart: ^1.3.2` (spine Stack).

## Tasks & Acceptance

**Execution:**
- [x] `lib/features/orders/data/order_status.dart` -- `OrderStatus` map: name, `StatusBadge` tone, `StatusChip` style, badge icon; `OrderStatus.of(name)` falls back to neutral and `status7`. `AppColors.badgeColor`/chip colors resolve tones, so no hex in the map.
- [x] `lib/app/theme/app_colors.dart`, `pubspec.yaml`, `assets/images/` -- tokens, `fl_chart`, two icons.
- [x] `lib/core/network/api_client.dart` -- `queryParameters` on `get`.
- [x] `lib/features/dashboard/data/status_stat.dart`, `status_page.dart`, `status_statistics_repository.dart` -- hand-written `fromJson`/`toJson`; `load({int page = 1})` returns `Result<StatusPage>`, never throws.
- [x] `lib/features/dashboard/cubit/status_statistics_{cubit,state}.dart` -- `load()`, `refresh()`, `seeMore()`, `open(index)`.
- [x] `lib/core/widgets/back_header.dart` -- chevron (pops) and title, optional trailing action; epic-orders reuses it.
- [x] `lib/features/dashboard/view/status_statistics_screen.dart` (library doc), `status_accordion_item.dart`, `ratio_ring.dart`, `status_statistics_skeleton.dart` -- the screen; router, app, shell title.
- [x] Mock collection and README -- two examples.
- [x] Tests: map names and unknown fallback; model parse and bad shape; repository page 1, page 2, failures; bloc_test per matrix; widget tests for first open, one open, see more append and hide, skeleton, error with Retry, reduced-motion ring, back header pops.

**Acceptance Criteria:**
- OKR-1: WHEN the merchant taps "show details" on the emulator, Status Statistics shall open on Pickup Rider Assigned with 76, 50371.50 and a 67% ring.
- INV-3: WHEN the merchant leaves `/dashboard/status`, the status statistics Cubit shall be closed.
- OKR-1: `flutter analyze --fatal-infos` and `flutter test` shall pass.

## Implementation Notes

On 13 December the Pixel 10 Pro opened the first six statuses from the live mock. Pickup Rider Assigned showed 76 orders, 50371.50 and a 67% ring. Picked Up closed the first item. See more appended Draft, Rescheduled and Failed To Deliver, then disappeared. Back returned to Dashboard. Analysis passed with fatal infos enabled. All 210 tests passed.

## Plan Change Log

Moved the status color resolvers to a feature extension so the shared theme stays independent of orders.

## Review Triage Log

| Finding | Verdict and resolution |
| --- | --- |
| Retry after navigation | Medium. The snackbar can outlive the route. Both callbacks ignore closed Cubits. A regression test covers both actions. |
| Theme import | Medium. Moved the three resolvers into StatusColors and removed the feature import from AppColors. |
| Plan date | Low. Corrected both dates to 13 December. |
| Mock page selection | Low. Verified live responses of six and three statuses, then checked the same sequence on the Pixel. |
| Refresh during pagination | A successful refresh discards pending pages from the old list. A regression test completes the second page after the refresh. |
| Prior plan change | No defect. The change records the merge of PR #13 and its cache fix. |

## Design Notes

State: `StatusStatisticsLoading`, `StatusStatisticsLoaded(items, hasMore, openIndex, refreshing, loadingMore)`, `StatusStatisticsFailed(failure)`. `refresh` and `seeMore` never emit Loading; their failures stay on the Loaded state as a one-shot `actionFailure` the view shows in a snackbar (via `BlocListener`), then clears. `open(index)` sets `openIndex`, or null when the open item is tapped again.

Mock bodies (charges as numbers; ratio is a whole percent):

```json
{"statuses": [{"status": "Pickup Rider Assigned", "orders": 76, "deliveryCharge": 50371.5, "ratio": 67}, ...5 more],
 "hasMore": true}
```

Page 2 holds Draft, Rescheduled, Failed To Deliver and `"hasMore": false`. Money shows with two decimals (`toStringAsFixed(2)`).

Badge glyphs follow the screen for the six drawn statuses (Pickup Rider Assigned and Delivered `Icons.add`, Picked Up, Confirmed and Partially Delivered `Icons.check`, Cancelled `Icons.pie_chart`) and the legend board for the other three (Draft `Icons.remove`; Rescheduled `Icons.circle_outlined`; Failed To Deliver `Icons.star_border`). White glyph on the tone.

The ring is a `PieChart` with two sections (tone, `surfaceTint`), 24px, `duration: Duration.zero` when `MediaQuery.disableAnimationsOf(context)`.

## Verification

**Commands:**
- `flutter analyze --fatal-infos` -- expected: no issues.
- `flutter test` -- expected: all pass.

**Manual checks (if no CLI):**
- Emulator after the user syncs the mock: show details, first item values, one-open, see more, back chevron returns to Dashboard.

The final review also verified that Retry disappears on exit and on another attempt, and that invalid ratios fail parsing. Analysis and 216 tests passed.
