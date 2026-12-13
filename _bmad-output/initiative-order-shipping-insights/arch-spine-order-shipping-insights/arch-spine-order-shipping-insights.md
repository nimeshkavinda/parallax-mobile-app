---
title: "Order shipping insights: architecture spine"
template: arch-spine
label: "Architecture Spine"
version: 1.0.0
category: delivery
status: final
created: 2026-12-12
updated: 2026-12-12
sources:
  - ../initiative-order-shipping-insights.md
  - ../.memlog.md
  - ../ux-system-order-shipping-insights/DESIGN.md
  - ../ux-system-order-shipping-insights/EXPERIENCE.md
  - ../../notes/2026-12-11-parallax-selection-test-brief.md
  - pubspec.yaml
---

# Order shipping insights: architecture spine

## Table of Contents

- [Context and inherited invariants](#context-and-inherited-invariants): OKR-1, INV-1 to INV-5, settled UX choices
- [Design paradigm and boundaries](#design-paradigm-and-boundaries): layers, data sources, status and remark overlay
- [Invariants and decisions](#invariants-and-decisions): AD-1 to AD-12
- [Consistency conventions](#consistency-conventions): naming, errors, config, tests
- [Stack](#stack): verified versions
- [Structural seed and operations](#structural-seed-and-operations): Firebase setup, cost, cut order, folders, data model
- [Contract index](#contract-index): Postman collection, push payload, Firestore paths
- [Capability map](#capability-map): E01 to E05 to modules
- [Explicitly deferred decisions](#explicitly-deferred-decisions)
- [Open questions](#open-questions)

## Context and inherited invariants

This spine governs the five capabilities of the [initiative](../initiative-order-shipping-insights.md): E01 sign-in, E02 dashboard, E03 orders, E04 tracking, E05 status push. There is no parent `arch-enterprise`.

| Inherited | Handle | Bound this spine must clear |
| --- | --- | --- |
| OKR-1 | Required features demoable | Passable: E01 to E05 run on the Android emulator against the mock. Good: plus unit tests on critical logic and README REQ-02 to REQ-04. Excellent: plus iOS simulator build |
| INV-1 | Flutter | The app is Flutter. Cloud Functions are TypeScript, outside the app |
| INV-2 | Figma | Screens follow [DESIGN.md](../ux-system-order-shipping-insights/DESIGN.md) and [EXPERIENCE.md](../ux-system-order-shipping-insights/EXPERIENCE.md), which win over Figma |
| INV-3 | Layering | Logic lives in Cubits and repositories, never in widgets (AD-1) |
| INV-4 | Failures | Every failure becomes a user-facing message (AD-2) |
| INV-5 | Secrets | No API keys, Firebase service credentials or private keys in git, including the Firebase client config (AD-10) |
| REQ-01 | Mock backend | Postman Mock Server serves all reads (AD-3) |

Settled before this spine and adopted here: Material 3 with `fl_chart`, Inter bundled, `go_router` shell route with a Drawer, the order detail as a modal sheet, one status-to-color map, a notifications list stored on the device.

Brownfield state: the repo is the `flutter create` starter (Flutter 3.50.1, Dart SDK `^3.14.0`, Android and iOS, `flutter_lints`). No app code to ratify.

## Design paradigm and boundaries

**Paradigm.** A layered, feature-first Flutter app. Each feature has a view, a Cubit, and a repository. Repositories own all I/O and return a `Result`. In React Native terms: the widget tree is the component tree, a Cubit is a Zustand store whose methods call `emit(newState)`, and a repository is an `api/` service module.

**Data sources.** The app reads from three places and writes to two.

| Source | Holds | App access |
| --- | --- | --- |
| Postman Mock Server | Login, merchant profile, dashboard stats, orders, mock remarks, routes | Read only, through Dio |
| Firestore | Live order statuses, added remarks, export metadata | Read statuses, write remarks and export metadata |
| Cloud Storage | Exported `.xlsx` files | Write own files |
| Device | Session token, notifications list, cached dashboard | Read and write |

**Overlay.** The mock never changes. `OrdersRepository` merges Firestore data on top of it: a Firestore status replaces the mock status, and Firestore remarks join the mock remarks, newest first. My Orders tile counts are counted on the device from the merged list. Dashboard and Status Statistics show the mock numbers as drawn.

```mermaid
flowchart TD
  subgraph App[Flutter app]
    View[Views and widgets] --> Cubit[Cubits]
    Cubit --> Repo[Repositories]
    Repo --> Api[ApiClient / Dio]
    Repo --> Fs[Firestore source]
    Repo --> St[Storage source]
    Repo --> Local[Local store]
    Push[PushService] --> Local
    Push --> Router[go_router]
  end
  Api --> Mock[(Postman Mock Server)]
  Fs --> Firestore[(Firestore)]
  St --> Bucket[(Cloud Storage)]
  Postman[Postman request] -->|x-api-key| Fn[updateOrderStatus Function]
  Fn --> Firestore
  Firestore -->|onDocumentWritten| Trigger[sendStatusPush Function]
  Trigger --> FCM[FCM topic merchant-id]
  FCM --> Push
```

Dependencies point down and out only. Views never import a repository, Dio, or Firebase.

**Status push sequence (E05).**

```mermaid
sequenceDiagram
  participant P as Postman
  participant U as updateOrderStatus
  participant F as Firestore
  participant T as sendStatusPush
  participant M as FCM
  participant A as App
  P->>U: POST {orderId, merchantId, status} + x-api-key
  U->>U: check key (401), check status name (400)
  U->>F: set orderStatus/{orderId}
  U-->>P: 200 {orderId, status, updatedAt}
  F->>T: onDocumentWritten
  T->>M: send to topic merchant-{merchantId}
  M->>A: notification + data
  A->>A: save to notifications list, tap opens detail sheet
```

**Auth and identity.** Merchant login goes to the mock (a spec non-goal says no real auth service). After it succeeds, the app signs in to Firebase anonymously. Firebase rules require that sign-in. Merchant isolation is not enforced in rules (AD-5).

**Telemetry for OKR-1.** OKR-1 is measured by a live run-through, so no runtime telemetry is needed. `flutter test` (Cubit tests plus the overlay merge and `failureMessage` unit tests) and the Functions tests are the Good-level gate.

## Invariants and decisions

### AD-1: Layers: view, Cubit, repository, source
- **Binds:** all
- **Prevents:** widgets calling Dio or Firebase, and logic split between widgets and Cubits (INV-3).
- **Rule:** Each feature has one or more Cubits. A Cubit calls only repositories. A repository calls only sources (`ApiClient`, Firestore, Storage, local store). Views read Cubit state and call Cubit methods. Repositories and Cubits reach views through `RepositoryProvider` and `BlocProvider`. No `get_it`.
- **Scoping:** Cubits are global only where state must outlive a screen. Everything else follows the screen's life.

  | Scope | Where it is provided | What |
  | --- | --- | --- |
  | Global | Once, above `MaterialApp.router` | `SessionCubit` (splash, login, logout and the `go_router` redirect read it) and `NotificationsCubit` (the bell badge is on every screen and pushes arrive anywhere) |
  | Route | `BlocProvider` in the `GoRoute` builder, closed when the route is popped | Dashboard, orders list, order detail, tracking and export Cubits. Each screen gets a fresh load, with no stale state to reset |
  | Root | `RepositoryProvider`, once at the root | Every repository, since none holds screen state |

- **Why:** The brief names Bloc. Cubit keeps the pattern with less boilerplate. See [DR-4](decisions/dr-4-cubit-layering.md).

### AD-2: Repositories return Result, failures map to copy in one place
- **Binds:** all
- **Prevents:** uncaught exceptions reaching widgets, and each screen wording errors its own way (INV-4).
- **Rule:** Every public repository method returns `Future<Result<T>>`. `Result` is a sealed class with `Ok(value)` and `Err(AppFailure)`. `AppFailure` is a sealed class: `network`, `unauthorized`, `notFound`, `server`, `storage`, `permission`, `unknown`. Repositories catch at the source boundary and never rethrow. One function, `failureMessage(AppFailure, {String? thing})`, returns the copy from EXPERIENCE Voice and State Patterns. As a safety net for unexpected errors, `main.dart` sets `FlutterError.onError` and `PlatformDispatcher.instance.onError` to log the error, and sets `ErrorWidget.builder` to a fallback screen, so a release build never shows the red error screen.

### AD-3: Postman mock serves every read
- **Binds:** E01, E02, E03, E04
- **Prevents:** a second read backend, and features fetching from different places (REQ-01).
- **Rule:** `ApiClient` wraps one Dio instance with the base URL from `MOCK_BASE_URL`. It adds `Authorization: Bearer <token>` after login. Endpoints and example bodies live in the committed Postman collection (Contract index). Mock IDs are the order IDs used everywhere else.

### AD-4: Firestore overlays live status and added remarks
- **Binds:** E03, E05
- **Prevents:** a status change or a new remark that disappears on the next load.
- **Rule:** `OrdersRepository` reads mock orders, then applies `orderStatus/{orderId}` (status wins) and `orders/{orderId}/remarks` (merged, newest first). The app writes remarks to Firestore only. The app never writes `orderStatus`. My Orders tile counts come from the merged list. Dashboard numbers come from the mock unchanged. See [DR-2](decisions/dr-2-mock-with-firestore-overlay.md).

### AD-5: Anonymous Firebase Auth, rules require it
- **Binds:** E01, E03, E05
- **Prevents:** open Firestore and Storage rules.
- **Rule:** After mock login succeeds, the app calls `signInAnonymously`. On logout it signs out. Firestore rules: `orderStatus` read if signed in, never written by clients. `remarks` create if signed in, with `text` 1 to 500 characters, `author` and `createdAt` present, and no update or delete. `exports` create if signed in and `uid` equals `request.auth.uid`. Storage: write `exports/{uid}/...` only when `uid` equals the caller, size under 5 MB, `.xlsx` content type.
- **Why:** Accepted limit: rules cannot tie an anonymous user to a merchant. The demo has one merchant. See [DR-5](decisions/dr-5-anonymous-firebase-auth.md).

### AD-6: Status changes enter only through `updateOrderStatus`
- **Binds:** E05
- **Prevents:** a second write path for status, and an open endpoint (E05-REQ-02).
- **Rule:** `updateOrderStatus` is an HTTPS Cloud Function. It reads `x-api-key` and compares it with the secret `STATUS_API_KEY`. A missing secret or a wrong key returns 401. It accepts `{orderId, merchantId, status}`, returns 400 when the status is not in the vocabulary (AD-11), then sets `orderStatus/{orderId}` to `{status, merchantId, updatedAt}`. It trusts the caller's `merchantId`, because only key holders get this far and the mock data is not in Firebase to check against. The README names this demo limit. See [DR-1](decisions/dr-1-blaze-and-status-function.md).

### AD-7: A Firestore trigger sends the push to a merchant topic
- **Binds:** E05
- **Prevents:** the app and the Function disagreeing on topic name or payload.
- **Rule:** `sendStatusPush` runs on `onDocumentWritten("orderStatus/{orderId}")`, so the first status write also fires. It skips writes where the status did not change. It sends to topic `merchant-<merchantId>` with title "Order status updated", body "Order `<orderId>` is now `<status>`.", and data `{type: "order_status", orderId, status, merchantId}`. The app subscribes to that topic after login and unsubscribes on logout.

### AD-8: One PushService owns received pushes
- **Binds:** E05, E03
- **Prevents:** pushes handled in screens, and tap handling that differs between cold start, background and foreground.
- **Rule:** `PushService` handles foreground messages (shown with `flutter_local_notifications`), background taps and the launch message. Each push is saved to the notifications list (newest first, cap 50) and then routed through `go_router` to `/orders/<orderId>`, which opens the detail sheet. Android 13 permission denial follows EXPERIENCE State Patterns.

### AD-9: Excel: build on device, save locally, then upload
- **Binds:** E03
- **Prevents:** treating Firestore as a file store, and a failed upload blocking the user's file (E03-REQ-02).
- **Rule:** `ExportRepository` builds the `.xlsx` from the list currently shown and saves it to Downloads as `<status>-orders.xlsx`. The local save is the user's success result. Then it uploads the bytes to `exports/<uid>/<timestamp>-<status>.xlsx` and writes `exports/{id}` with `{uid, merchantId, status, rowCount, storagePath, createdAt}`. An upload failure does not fail the export and is not shown to the user. It is logged only. See [DR-3](decisions/dr-3-excel-export.md).

### AD-10: Config and secrets
- **Binds:** all
- **Prevents:** secrets in git (INV-5), and config read in more than one way.
- **Rule:** App config (`MOCK_BASE_URL`, `MERCHANT_BRAND_NAME`) comes from a gitignored `config/dev.json` passed with `--dart-define-from-file`. `config/dev.example.json` is committed. The Maps key sits in gitignored `android/local.properties` and reaches the manifest through a placeholder, restricted to the app's package and SHA-1. Firebase client config (`lib/firebase_options.dart`, `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`) is gitignored, because it holds a client API key and INV-5 bans API keys. A committed `lib/firebase_options.example.dart` shows the shape, and the README tells a reviewer to run `flutterfire configure` against their own Firebase project. `STATUS_API_KEY` lives in Secret Manager and a gitignored Postman environment. See [DR-6](decisions/dr-6-config-and-secrets.md).

### AD-11: One status vocabulary, mirrored once
- **Binds:** E02, E03, E05
- **Prevents:** a status that the Function accepts but the app cannot color, or the reverse.
- **Rule:** The nine status names in EXPERIENCE Status Vocabulary are canonical. Dart holds them in one `OrderStatus` map with colors and chip style. `functions/src/statuses.ts` holds the same names. A test on each side asserts the same nine names. Unknown names in the app fall back to neutral.
- [ADOPTED] from EXPERIENCE.md.

### AD-12: Session on the device
- **Binds:** E01
- **Prevents:** a token in plain prefs, and Remember me behaving differently across screens.
- **Rule:** `SessionRepository` stores the token and merchant profile in `flutter_secure_storage` only when Remember me is checked, else in memory. The splash restores the session, re-runs `signInAnonymously` and resubscribes the topic. Notifications and cached dashboard numbers live in `shared_preferences` as JSON.

## Consistency conventions

| Concern | Convention |
| --- | --- |
| Folders | Feature-first: `lib/features/<feature>/{data,cubit,view}`. Shared code in `lib/core/` and `lib/app/` |
| Files and types | `snake_case.dart` files; `PascalCase` types; one public widget or class per file |
| Cubit state | One immutable state class per Cubit with `equatable`; load states as a sealed class: `initial`, `loading`, `loaded`, `failure` |
| Models | Hand-written `fromJson` and `toJson`, no code generation. Parse at the repository boundary, never in views |
| IDs | Strings as the mock gives them (`CF0003034`, `MC-0002`) |
| Dates | ISO 8601 UTC strings in JSON and Firestore `Timestamp`; shown in local time |
| Money | LKR as `num`, formatted with two decimals in the view layer only |
| Errors | `Result` and `AppFailure` (AD-2). Functions return `{error: {code, message}}` with 400, 401 or 500 |
| Routing | `go_router` paths: `/splash`, `/login`, `/dashboard`, `/dashboard/status`, `/orders`, `/orders/status/:status`, `/orders/:orderId` (sheet), `/orders/:orderId/track`, `/notifications` |
| Theme | All colors, type and spacing come from `ThemeData` built from DESIGN.md tokens. No hex values in widgets |
| Comments | Dart doc comments (`///`) on every public class, method and widget, plus a short library doc comment at the top of each feature's main file saying what the feature owns. Inline comments only for a non-obvious why. The brief asks to "Thoroughly comment on your code" and reviewers grade it, so this beats the usual why-only habit |
| Tests | `bloc_test` for every Cubit, with `mocktail` fakes for repositories and sources. Plain unit tests for the logic Cubit tests fake away: the `OrdersRepository` overlay merge (a Firestore status beats the mock status, remarks merge newest first, My Orders tile counts come from the merged list) and `failureMessage` (each `AppFailure` case maps to its EXPERIENCE copy). Functions: unit tests for 401 on a missing or wrong key and 400 on a bad status |
| Commits | Conventional Commits; gitflow branches off `develop` |

## Stack

Versions checked on pub.dev and npm on 2026-12-12. Stories pin with caret ranges.

| Name | Version | Use |
| --- | --- | --- |
| Flutter / Dart | 3.50.1 / SDK `^3.14.0` | App (installed) |
| flutter_bloc | 9.1.3 | Cubits, providers |
| equatable | 3.0.0 | State equality |
| go_router | 18.2.0 | Routing |
| dio | 5.11.1 | HTTP to the mock |
| firebase_core | 5.2.0 | Firebase init |
| firebase_auth | 7.1.0 | Anonymous sign-in |
| cloud_firestore | 7.2.0 | Overlay, remarks, export metadata |
| firebase_storage | 14.1.0 | Excel upload |
| firebase_messaging | 17.1.0 | Push |
| flutter_local_notifications | 23.0.4 | Foreground push display |
| google_maps_flutter | 2.20.1 | E04 map |
| fl_chart | 1.3.2 | Ratio ring |
| excel | 4.0.6 | `.xlsx` build. Last release 2024-08-20. The E03 story first builds a small file with it on Dart 3.14; if that fails, it switches to `syncfusion_flutter_xlsio` (from memory, not verified: free community license) |
| flutter_secure_storage | 11.2.0 | Session token |
| shared_preferences | 2.5.6 | Notifications list, dashboard cache |
| bloc_test / mocktail | 10.0.2 / 1.0.5 | Tests |
| firebase-functions / firebase-admin | 7.4.0 / 14.6.0 | Cloud Functions (TypeScript) |
| firebase-tools | 15.39.0 | Deploy, emulators |
| Node.js runtime | 22 | Functions runtime. From memory: confirm at `firebase init functions` |

Kept: `material_ui`. Flutter 3.50.1 deprecates importing Material from `package:flutter/material.dart`, so widgets import `package:material_ui/material_ui.dart` (user decision 2026-12-12).

## Structural seed and operations

**Environments.** One Firebase project on the Blaze plan, used for the demo. One Postman Mock Server. No staging. Functions can run in the Firebase emulator for tests.

**Setup the user does** (the agent gives steps and checks the output):

1. Create the Firebase project in the console, upgrade to Blaze, add a budget alert of USD 1.
2. Enable Anonymous Auth, Firestore, Storage and Cloud Messaging.
3. Run `flutterfire configure` for Android and iOS.
4. Set the secret: `firebase functions:secrets:set STATUS_API_KEY`.
5. Create a Maps SDK for Android key, restricted to the package and SHA-1.
6. Check `git status` shows none of the files step 3 wrote. `.gitignore` covers them.
7. Import `postman/` into Postman, create the mock server, paste its URL into `config/dev.json`.

**Cost envelope.** Expected spend USD 0. Functions stay far inside the Blaze no-cost tier. Artifact Registry is free to 500 MB. The budget alert is the cap.

**Pre-ship gate.** `flutter analyze` clean, `flutter test` green, Functions tests green, a secret scan clean with no exceptions, and a run-through of EXPERIENCE Flows 1 to 5 on the Android emulator.

**Cut order.** If time runs short before end of day 2026-12-14 +0530, drop these first, top to bottom. OKR-1 Passable (E01 to E05 working on the Android emulator) survives every cut. The user approved this order on 2026-12-12.

| Order | Dropped | What replaces it | Effect on OKR-1 |
| --- | --- | --- | --- |
| 1 | Storage upload and export metadata (AD-9, second half) | The file saves to Downloads only. The README explains why Firestore is not a file store | None. E03-REQ-02 still met |
| 2 | Live My Orders tile counts after a push (AD-4) | Tiles show the mock counts. Order chips still show the new status on refresh | None |
| 3 | Notifications list behind the bell (AD-8) | The bell is hidden. The push still arrives and a tap opens the order | None. E05-REQ-01 still met |
| 4 | Remarks saved to Firestore (AD-4) | A new remark stays in memory for the session and is lost on restart. The README lists this as partly covered (REQ-04) | Passable still demoable |

Never cut: the status Function and its trigger, Cubit unit tests (OKR-1 Good), and the README.

**Directory scaffold.**

```text
lib/
  main.dart
  app/            router, theme, providers
  core/           result, failures, api_client, config, local_store, push_service
  features/
    auth/         data, cubit, view (splash, login)
    dashboard/    data, cubit, view
    orders/       data, cubit, view (grid, list, detail sheet, remarks, export)
    tracking/     data, cubit, view
    notifications/ data, cubit, view
functions/src/    index.ts, statuses.ts, tests
postman/          collection, environment.example
config/           dev.example.json
lib/firebase_options.example.dart   (real file gitignored)
firestore.rules  storage.rules  firebase.json
```

**Core entities** (names and links only; fields belong to the epics).

```mermaid
erDiagram
  MERCHANT ||--o{ ORDER : ships
  ORDER ||--o| ORDER_STATUS : "live status (Firestore)"
  ORDER ||--o{ REMARK : has
  ORDER ||--o| ROUTE : "tracked by"
  MERCHANT ||--o{ EXPORT : downloads
  ORDER_STATUS ||--o{ NOTIFICATION : "pushes (device)"
```

## Contract index

| Contract | Status | Owning epic | Canonical path |
| --- | --- | --- | --- |
| Mock API endpoints and examples | planned | E01 first, others add theirs | `postman/parallax-mock.postman_collection.json` |
| Status change API (`updateOrderStatus`) | planned | E05 | `functions/src/index.ts`, request in the Postman collection |
| Push payload | defined in AD-7 | E05 | `functions/src/index.ts` and `lib/core/push_service.dart` |
| Status vocabulary | adopted | E03 | EXPERIENCE.md; mirrored in `lib/features/orders/data/order_status.dart` and `functions/src/statuses.ts` |
| Firestore and Storage paths and rules | defined in AD-4, AD-5, AD-9 | E03, E05 | `firestore.rules`, `storage.rules` |

## Capability map

| Capability | Location | Governing decisions |
| --- | --- | --- |
| E01 Sign-in | `features/auth`, `core/api_client` | AD-1, AD-2, AD-3, AD-5, AD-12 |
| E02 Dashboard | `features/dashboard` | AD-1, AD-2, AD-3, AD-11 |
| E03 Orders, Excel, remarks | `features/orders` | AD-3, AD-4, AD-5, AD-9, AD-11 |
| E04 Tracking | `features/tracking` | AD-3, AD-10 |
| E05 Status push | `functions/`, `core/push_service`, `features/notifications` | AD-6, AD-7, AD-8, AD-11 |

## Explicitly deferred decisions

| Deferred | Owner | Revisit when |
| --- | --- | --- |
| Mock endpoint paths and JSON bodies | E01 to E04 stories | Each story adds its endpoints to the collection |
| Model fields | Each epic | The story that first reads the data |
| How the `.xlsx` reaches Downloads on Android (MediaStore package) | E03 | The export story; also the `excel` package check |
| Route data shape and map camera behavior | E04 | The tracking story |
| Custom tokens with a `merchantId` claim | Post-demo | A second merchant appears |
| iOS push | Out of scope | Paid Apple account (initiative Boundaries) |

## Open questions

None open. Every spine question was settled with the user on 2026-12-12.
