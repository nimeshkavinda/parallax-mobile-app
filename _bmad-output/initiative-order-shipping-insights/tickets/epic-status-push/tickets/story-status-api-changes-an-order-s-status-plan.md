---
title: "Status API changes an order's status"
type: feature
ticket: '1'
created: '2026-12-13'
status: built
baseline_revision: '02e3d9386e2f54e84219155777aee56d29598c51'
route: full
route_source: auto
risk: high
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
followup_review_recommended: false
context:
  - _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md
  - _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-1-blaze-and-status-function.md
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md
  - AGENTS.md
warnings: []
deferred: []
---

<intent-contract>

## Intent

**Traces:** E05-REQ-02, AD-11, INV-5, OKR-1

**Problem:** Nothing can change an order's live status. The Postman mock only replays, so the demo needs a real backend call that writes `orderStatus/{orderId}`, which the app's overlay reads.

**Approach:** Add a TypeScript `functions/` project with an HTTPS Function `updateOrderStatus` (asia-south1, `STATUS_API_KEY` secret). Keep the request logic in a pure handler with injected secret, writer and clock so it is unit tested without the emulator. Add the Postman request, an environment example and ignore rules.

## Boundaries & Constraints

**Always:** INV-5: no key, Function URL with a real project, or service credential in git; the real Postman environment `postman/parallax.postman_environment.json` and `functions/.secret.local` are gitignored. Key compare uses `crypto.timingSafeEqual` only after an equal byte length check. A missing or empty secret fails closed with 401. Errors are `{error: {code, message}}`. The key check runs before body validation. `///`-style doc comments (`/** */` in TS) on every exported symbol. No planning IDs, story numbers or React Native notes in code or comments.

**Never:** No app (Dart) changes; the app never writes `orderStatus`. No `sendStatusPush` trigger or FCM (story 5.2). No Firestore or Storage rules changes (owned by the orders work in flight). No deploys, secret setting, logins or other cloud writes. No global installs. No test framework beyond `node:test`.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| E05-REQ-02 | Happy path | POST, right key, `{orderId:"CFC0060300", merchantId:"MC-0002", status:"Delivered"}` | 200 `{orderId, status, updatedAt}` (ISO 8601 UTC); writer called once with `orderStatus/CFC0060300` = `{status, merchantId, updatedAt}` | No error expected |
| E05-REQ-02 fail closed | Secret missing or empty | secret undefined or `""` (or reading it throws) | 401 error body; no write | 401 `unauthorized` |
| E05-REQ-02 missing key | No `x-api-key` | header absent | 401 error body; no write | 401 `unauthorized` |
| E05-REQ-02 wrong key | Same-length wrong key | key differs, equal length | 401 error body; no write | 401 `unauthorized` |
| E05-REQ-02 length mismatch | Key `"wrong"` vs longer secret | lengths differ | 401; `timingSafeEqual` not called | 401 `unauthorized` |
| E05-REQ-02 bad body | Any of orderId, merchantId, status missing, empty, or not a string; body not an object | | 400 error body; no write | 400 `invalid_request` |
| AD-11 bad status | `status:"Lost"` | | 400 error body naming the allowed statuses; no write | 400 `invalid_status` |
| E05-REQ-02 path safety | orderId contains `/` | `"a/b"` | 400; no write | 400 `invalid_request` |
| E05-REQ-02 write failure | Writer rejects | | 500 error body; error logged | 500 `write_failed` |
| E05-REQ-02 method | GET | | 405 error body; no write | 405 `method_not_allowed` |

</intent-contract>

## Code Map

- `lib/features/orders/data/order_status.dart` -- read only. `OrderStatus.all` keys are the nine Dart names; the mirror test parses them.
- `firebase.json` -- holds only the `flutter` block today. Add a `functions` entry; keep the rest byte-for-byte so a concurrent `firestore` rules entry merges cleanly.
- `postman/parallax-mock.postman_collection.json` -- folders `Auth`, `Dashboard` (orders folder may land concurrently). Append one new folder at the end.
- `postman/README.md` -- add a status API section.
- `.gitignore` -- append the new ignores at the end.
- `.github/workflows/checks.yml` -- read only. Runs `npm ci && npm test` in `functions/` on Node 22 when `functions/package.json` exists, so `package-lock.json` must be committed.

## Tasks & Acceptance

**Execution:**
- [x] `functions/package.json`, `functions/package-lock.json`, `functions/tsconfig.json` -- Node 22 engine; deps `firebase-functions@^7.4.0`, `firebase-admin@^14.6.0`; dev `typescript@~5.9.3`, `@types/node@^22`; scripts `build` (tsc), `test` (build then `node --test` over compiled tests); `main` points at the compiled index; strict TS -- CI runs `npm ci && npm test`.
- [x] `functions/src/statuses.ts` -- the nine names in EXPERIENCE order as a readonly tuple, a `OrderStatusName` type and an `isOrderStatus` guard.
- [x] `functions/src/update_order_status.ts` -- pure `handleUpdateOrderStatus(request, deps)` returning `{status, body}`; `apiKeyMatches(provided, secret)` doing the length check then `timingSafeEqual` (compare function injectable for the length test).
- [x] `functions/src/index.ts` -- `onRequest({region: "asia-south1", secrets: [STATUS_API_KEY]})` that wires the handler to `defineSecret("STATUS_API_KEY")`, Admin Firestore `set` with a `Timestamp`, and `Date`; logs write failures with `logger.error`.
- [x] `functions/test/update_order_status.test.ts` -- one test per matrix row.
- [x] `functions/test/statuses.test.ts` -- asserts the list equals exactly the nine EXPERIENCE names, and equals the keys parsed from `lib/features/orders/data/order_status.dart`.
- [x] `firebase.json` -- add `functions: [{source: "functions", codebase: "default", ignore: [...], predeploy: ["npm --prefix \"$RESOURCE_DIR\" run build"]}]`.
- [x] `postman/parallax-mock.postman_collection.json` -- folder `Status API` with request `Update order status`: POST `{{STATUS_FUNCTION_URL}}`, header `x-api-key: {{STATUS_API_KEY}}`, `Content-Type: application/json`, body for CFC0060300, MC-0002, Delivered.
- [x] `postman/environment.example` -- Postman environment JSON with `STATUS_FUNCTION_URL` and `STATUS_API_KEY` placeholders.
- [x] `postman/README.md` -- how to copy the example to `postman/parallax.postman_environment.json`, set the secret, and send the request; name the trusted merchantId limit.
- [x] `.gitignore` -- `/postman/parallax.postman_environment.json`, `/functions/node_modules/`, `/functions/lib/`, `/functions/.secret.local`.

**Acceptance Criteria:**
- AD-11: The Functions tests shall fail if `statuses.ts` and the Dart `OrderStatus` map differ in any name.
- INV-5: WHEN `postman/parallax.postman_environment.json` and `functions/.secret.local` exist, `git status` shall not list them.
- OKR-1: `npm test` in `functions/` shall pass every matrix row.

## Implementation Notes

- `functions/` compiles `src/` and `test/` to `functions/lib/`; `main` is `lib/src/index.js` and `npm test` runs `node --test "lib/test/**/*.test.js"` after `tsc`. TypeScript uses `node16` module resolution so the `firebase-functions` subpath exports resolve.
- `statuses.test.ts` parses the keys of `OrderStatus.all` from the Dart file. Renaming one Dart key made it fail (checked by hand, then reverted).
- The test key is built with `"k".repeat(24)` so the secret scan has no literal to flag.
- Emulator smoke ran with the Functions emulator only: the Firestore emulator needs Java 21 or later and this machine has Java 17. Against `demo-parallax-status`, 401 (wrong and missing key), 400 `invalid_status` for `Lost` and 405 for GET all matched. The valid request returned 500 `write_failed` with the error logged, because no Firestore emulator was running. The 200 path with a real write is covered by unit tests only.
- `gitleaks` is not installed locally, so the secret scan runs only in CI.
- Orchestrator follow-up: the full emulator smoke ran with Android Studio's bundled Java 21 (Functions on 5111, Firestore on 18183, demo project `demo-parallax-status`). The right key returned 200 and wrote `orderStatus/CFC0060300` with status, merchantId and updatedAt; a wrong key returned 401; `Lost` returned 400. A checksum-verified gitleaks 8.30.1 binary in the session scratchpad scanned the tracked and new files: no leaks.
- Review patches applied by the orchestrator directly (small edits): merchantId format check, README and collection error lists, clean `lib/` before each build.

## Plan Change Log

- `Deps` gained `logError(message, error)`, wired to `logger.error` in `index.ts`, so the matrix row "error logged" is asserted in a unit test instead of living only in the adapter.

## Review Triage Log

### 2026-12-13 — Review pass
- verdicts: 5 findings — high 0, medium 1, low 4, false 0, maybe-false 0
- findings:
  - `[low]` `[reject]` orderId values Firestore refuses (`.`, `..`, `__x__`, over 1500 bytes) return 500 instead of 400 — real, but a demo caller sends mock order IDs; the fix adds several guard branches for inputs nobody sends in practice.
  - `[medium]` `[patch]` merchantId accepted with characters an FCM topic name cannot hold, so the push trigger would fail later — added a `[A-Za-z0-9-_.~%]+` check returning 400 `invalid_request`, with a test for `"MC 0002"`.
  - `[low]` `[patch]` `postman/README.md` failure list incomplete for `invalid_request` — listed every case.
  - `[low]` `[patch]` collection request description omits 405 — added it.
  - `[low]` `[patch]` stale compiled tests in `functions/lib/` could keep running locally — `build` now removes `lib/` before `tsc`.

## Design Notes

The handler is pure so tests need no emulator and CI needs no Java:

```ts
export interface Deps {
  readSecret(): string | undefined;      // may throw: treat as missing
  writeStatus(orderId: string, data: StatusWrite): Promise<void>;
  now(): Date;
}
export async function handleUpdateOrderStatus(req: {method: string; apiKey?: string; body: unknown}, deps: Deps): Promise<{status: number; body: unknown}>
```

`index.ts` adapts the Express request (`req.get("x-api-key")`) to that shape. 405 for non-POST is plain HTTP and adds no new error shape.

## Verification

**Commands:**
- `cd functions && npm ci && npm test` -- expected: all tests pass.
- `cd functions && npx tsc --noEmit -p .` -- expected: no errors.
- `flutter analyze --fatal-infos && flutter test` -- expected: clean and green (no Dart changes).
- `gitleaks dir . --no-banner` or `gitleaks git --no-banner` if available -- expected: no leaks.

**Manual checks (if no CLI):**
- Local emulator smoke, scratch config only, demo project `demo-parallax-status`, Functions and Firestore emulators on non-default ports: POST with the right key writes `orderStatus/CFC0060300` and returns 200; wrong key returns 401; status `Lost` returns 400.
- `git status --ignored` after creating the real Postman environment and `.secret.local`: both listed as ignored only.

## Auto Run Result

Status: built

- Summary: new TypeScript `functions/` project with the `updateOrderStatus` HTTPS Function (asia-south1, `STATUS_API_KEY` secret, fail closed, constant-time key compare, 400 on bad body or status, writes `orderStatus/{orderId}`), the status vocabulary mirror and its Dart cross-check test, the Postman request and environment example, and ignore rules.
- Files: `functions/` (package, lockfile, tsconfig, `src/index.ts`, `src/update_order_status.ts`, `src/statuses.ts`, two test files); `firebase.json` (functions entry); `postman/parallax-mock.postman_collection.json` (Status API folder); `postman/environment.example`; `postman/README.md` (Status API section); `.gitignore`.
- Review: 4 patches applied (1 medium, 3 low), 0 deferred, 1 low rejected (Firestore-invalid order IDs return 500, see triage log).
- Follow-up review recommended: false (one medium patched; no high).
- Verification: `npm ci && npm test` 33 pass; `tsc --noEmit` clean; `flutter analyze --fatal-infos` no issues; `flutter test` 216 pass; emulator smoke 200/401/400 with the Firestore document written; gitleaks no leaks; `git status --ignored` shows the real Postman environment and `functions/.secret.local` as ignored only.
- Residual risks: not deployed. The user sets the secret, deploys, sets the Artifact Registry cleanup policy and runs the Postman request against the live Function. `firebase.json` is one line, so a concurrent `firestore` entry conflicts textually and needs a manual merge keeping both keys.

## Integration review

The Firestore and Functions configuration now coexist. The collection keeps the Orders examples and the Status API request. Reopened the earlier document ID finding after five failing regression cases. Invalid IDs now return 400 without a write, including reserved names, invalid Unicode and IDs over 1,500 UTF-8 bytes.
