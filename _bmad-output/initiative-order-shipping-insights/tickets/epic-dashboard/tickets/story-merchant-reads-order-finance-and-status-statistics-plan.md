---
title: 'Merchant reads order, finance and status statistics'
type: feature
ticket: 1
created: '2026-12-12'
status: done
baseline_revision: '3eff9d2664fc61bf6cd60ce0c43d7e21a68cd502'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
  - AGENTS.md
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md
  - _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md
  - figma/dashboard.png
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** E02-REQ-01, E02-REQ-02, E02-REQ-03, INV-2, INV-3, INV-4, OKR-1

**Problem:** After login the merchant sees a placeholder. The brief requires order, finance and status statistics widgets.

**Approach:** A route-scoped `DashboardCubit` loads one mock `GET /dashboard` response through a `DashboardRepository` that caches the last good response, and the view draws the three Dashboard 4 cards with skeleton, error, refresh and offline states.

## Boundaries & Constraints

**Always:** INV-2 cards follow Dashboard 4 (Orders and Finance radius 8, no shadow; Status card radius 16 with shadow; footer at the end of the scroll). INV-3 logic in the Cubit and repository only. INV-4 every failure shows copy from `failureMessage`. Numbers are shown exactly as the mock gives them.

**Decisions (user, 2026-12-12):** Money values stay as drawn ("4.8k") and the money labels carry the currency, for example "Total Delivery Charge (LKR)". New mock endpoints reach the live mock through a sync step in the local Postman wizard that updates the existing collection in place with the Postman API; the API key stays in the gitignored `.wizard.local.env`, and the mock URL never changes.

**Never:** Adjust numbers from Firestore. Show the bell (epic-status-push story 3, now dropped). Build the per-status accordion (epic-dashboard story 2). Add packages beyond those already in pubspec.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| E02-REQ-01 | Load | Mock returns the dashboard | Orders card: 3.1k Orders Count, 4.8k Total Delivery Charge | No error expected |
| E02-REQ-02 | Load | Same | Finance card: 234.1k, 122.3k, 678.7k, 101.1k | No error expected |
| E02-REQ-03 | Show details | Tap "show details" | `/dashboard/status` opens a placeholder | No error expected |
| E02-REQ-01 | Short numbers | 234112.75 / 999 | "234.1k" / "999" | No error expected |
| INV-4 | First load | Load in flight, no data yet | Skeleton cards shaped like the real ones | No error expected |
| INV-4 | Refresh | Pull while loaded | Current numbers stay until new ones arrive | Failed refresh keeps numbers, shows Offline caption |
| INV-4 | Error, no cache | `Err(network)`, empty cache | "Can't load dashboard." and Retry | Retry reloads |
| INV-4 | Error, cache | `Err(network)`, cache present | Cached numbers with "Offline" caption | No error expected |
| INV-4 | Bad cache | Cache holds malformed JSON | Treated as no cache | No crash |
| OKR-1 | Tests | `flutter test` | bloc_test: success, failure with cache, failure without cache, refresh | Must pass |

</frozen-after-approval>

## Code Map

- `lib/core/network/api_client.dart` -- has only `post`; add a `get` with the same doc style. Bearer and 401 expiry already apply to every non-login path.
- `lib/core/network/dio_failure.dart` -- reuse `failureFromDio`.
- `lib/core/local_store.dart` -- `LocalStore.dashboard` key exists and logout already clears it; add `readCache(key)` and `writeCache(key, value)` over `SharedPreferencesAsync`. `test/helpers/memory_store.dart` implements `LocalStore`, so extend it too.
- `lib/core/errors/failure_message.dart` -- `failureMessage(f, thing: 'dashboard')` already yields "Can't load dashboard." for server, not found and unknown; network yields the connection copy. Story wants "Can't load dashboard." for the no-cache error: show `failureMessage(f, thing: 'dashboard')` as the card text.
- `lib/app/router.dart`, `lib/app/app_routes.dart` -- replace `DashboardPlaceholder` with `BlocProvider(create: DashboardCubit(...)..load(), child: DashboardScreen())`; add `dashboardStatus = '/dashboard/status'` to routes and `signedIn`.
- `lib/app/shell/signed_in_shell.dart` -- `titleFor` returns "Status Statistics" for the status route.
- `lib/app/theme/app_colors.dart` -- add `cardShadow` (`0 4 4 rgba(0,0,0,0.10)`) and `linkSoft` (`#6ACCF5`); `app_theme.dart` text slots: `headlineSmall` stat-value, `titleSmall` card-title, `bodyLarge` stat-label.
- `lib/core/widgets/powered_by_footer.dart` -- reuse.
- `figma/assets/icon-*.png` -- copy the seven dashboard icons named in DESIGN's asset map into `assets/images/`.
- `postman/parallax-mock.postman_collection.json`, `postman/README.md` -- add `GET /dashboard` with a 200 example.
- `lib/features/dashboard/view/dashboard_placeholder.dart` -- delete; tests referencing it move to the new screen.

## Tasks & Acceptance

**Execution:**
- [x] `lib/core/network/api_client.dart` -- add `get(path)` -- the dashboard is the first read.
- [x] `lib/core/local_store.dart`, `test/helpers/memory_store.dart` -- cache read and write by key.
- [x] `lib/features/dashboard/data/dashboard_stats.dart` -- model with hand-written `fromJson`/`toJson`.
- [x] `lib/features/dashboard/data/dashboard_repository.dart` -- `load()` returns `Result<DashboardSnapshot>` (stats plus `fromCache`); writes cache on success, falls back to cache on failure.
- [x] `lib/features/dashboard/cubit/dashboard_{cubit,state}.dart` -- sealed load states; `load()` and `refresh()`.
- [x] `lib/features/dashboard/view/` -- `dashboard_screen.dart` (library doc), stat card, status summary card, skeleton, `compact_number.dart` formatter.
- [x] `lib/features/dashboard/view/status_statistics_placeholder.dart` and router, routes, shell title.
- [x] Theme tokens and assets as in the Code Map.
- [x] `postman/parallax-mock.postman_collection.json`, `postman/README.md` -- add `GET /dashboard`; give the collection a fixed `_postman_id` so syncs target one collection. `scripts/wizard-postman.sh` (local, gitignored) -- add the sync step: ask once for a Postman API key, save it to `.wizard.local.env`, find the collection by name, `PUT` the file to it. Never print the key.
- [x] Tests: formatter, model, repository (cache write, fallback, bad cache), bloc_test cases from the matrix, widget tests for skeleton, error with Retry, offline caption, show details route.

**Acceptance Criteria:**
- OKR-1: WHEN the merchant logs in on the Android emulator, the dashboard shall show the three cards with the Dashboard 4 values.
- INV-4: WHEN the app relaunches offline after a successful load, the dashboard shall show the cached numbers with "Offline".
- OKR-1: `flutter analyze --fatal-infos` and `flutter test` shall pass.

## Implementation Notes

- The no-cache error card shows "Can't load dashboard." as its headline, then `failureMessage(f, thing: 'dashboard')` below it when that differs (the connection copy for a network failure). The headline comes from a new `loadFailedMessage(thing)` in `failure_message.dart`, which `failureMessage` now reuses, so copy stays in one file.
- `DashboardSnapshot` has its own file (one public class per file). `StatItem` is a small data class next to `StatCard`.
- Finance values use `titleLarge` at weight 800 for stat-value-sm, noted in the `buildAppTheme` doc.
- `/dashboard/status` is a child route of `/dashboard`, so the Dashboard and its Cubit stay underneath.
- A failed cache write does not fail the load; a cache that fails to parse counts as no cache.
- The Postman sync is `scripts/wizard-postman.sh sync`. It sends the remote collection's own `_postman_id` back in the PUT body, because an imported collection keeps the id Postman gave it.
- Live mock not yet synced (needs the user's Postman API key), so the emulator run showed the 404 error card. Loaded layout checked with a throwaway golden render at 1.0 and 1.3 text scale.

## Plan Change Log

## Review Triage Log

Quick review, 2026-12-13 (lens: quick, 8 findings):

| # | Finding | Verdict | Route |
|---|---|---|---|
| 1 | "Offline" caption is view text and also shows for server or bad-body failures with a cache | low: EXPERIENCE treats any load failure with a cache as Offline; the caption is a state label, not failure copy | rejected |
| 2 | A dashboard response landing after logout can rewrite the cleared cache | low: needs logout during an in-flight request, then a failed load on the next login; single-merchant demo; fix needs a session check in the repository | rejected, then fixed in PR #13 after an automated security review: the repository skips the cache write when the session changed mid-request |
| 3 | Status card is taller than 66px and the skeleton draws 66px | low: the 48dp tap target floor makes it taller; a small jump on first load | rejected |
| 4 | No on-screen back from the Status Statistics placeholder | low: system back works; story 2.2 replaces the screen and owns its back header | rejected, note added to 2.2 |
| 5 | Mock guide pointed at a gitignored script and wrongly credited `_postman_id` | medium | patched: guide now explains editing in place |
| 6 | `ApiClient.get` doc comment said it returns the body | low | patched |
| 7 | Status card icon size duplicated | low | patched to `StatCard.iconSize` |
| 8 | `compactNumber(-0.4)` gives "-0" | low: amounts are never negative | rejected |

After patches: `flutter analyze --fatal-infos` clean, 169 tests pass, Gitleaks clean.


## Design Notes

One endpoint returns all three cards, so one Cubit and one repository call. State: `DashboardLoading`, `DashboardLoaded(stats, offline, refreshing)`, `DashboardFailed(failure)`. Refresh emits `refreshing: true` on the loaded state, never `DashboardLoading`, so numbers stay visible.

Mock body:

```json
{"orders": {"count": 3124, "deliveryCharge": 4812.5},
 "finance": {"invoiceValue": 234112.75, "pendingInvoice": 122318.0,
             "paidInvoiceValue": 678742.25, "approvedInvoice": 101095.5}}
```

`compactNumber`: below 1,000 shown whole; otherwise one decimal plus "k" (or "M" from 1,000,000).

## Verification

**Commands:**
- `flutter analyze --fatal-infos` -- expected: no issues.
- `flutter test` -- expected: all pass.

**Manual checks (if no CLI):**
- Emulator: log in, see the three cards with Dashboard 4 values; tap show details; airplane mode relaunch shows Offline.
