---
title: "DR-1: Blaze plan and a status Cloud Function"
template: decision-record
version: 1.4.0
category: decisions
status: final
created: 2026-12-12
updated: 2026-12-12
---

# DR-1: Blaze plan and a status Cloud Function

## Status

Accepted. The user decided on 2026-12-12, with Winston.

## Context

E05-REQ-01 needs a Firebase push when an order's status changes. E05-REQ-02 needs an API call that changes the status. A Postman Mock Server replays saved responses, so it cannot store a change or send a push. Cloud Functions and Cloud Storage need the Firebase Blaze plan, which needs a card on file.

## Options considered

| Option | For | Against |
| --- | --- | --- |
| Blaze: HTTPS Function writes Firestore, a trigger sends FCM | Real backend path; no key file to hold; smooth demo | Needs a card; small deploy setup |
| Spark: Postman calls the mock, then Firestore REST and FCM v1 directly | No card | Needs a service account key outside the repo; the OAuth token lasts 1 hour and Postman cannot sign it, so a script runs before each demo; no Storage |
| Small real server on Render or Railway | Status and remarks persist; free Firebase plan | About half a day more, plus a host that sleeps when idle |

## Decision

We will use the Blaze plan. Postman calls the `updateOrderStatus` HTTPS Function, which writes `orderStatus/{orderId}`. A `sendStatusPush` trigger then sends the FCM message to the merchant topic (AD-6, AD-7).

## Consequences

- Easier: the demo is one Postman request. The Function uses its own Google identity, so no service account key exists (INV-5).
- Harder: the repo gains a `functions/` TypeScript project and a deploy step.
- Cost: expected USD 0 inside the no-cost tier. A USD 1 budget alert guards it.
- Follow-up: the user upgrades the project and sets `STATUS_API_KEY`.

## Confirmation

A Postman status change produces a push on the Android emulator (initiative Done when).

## Links

- [Functions need Blaze to deploy](https://firebase.google.com/docs/functions/get-started)
- [Functions FAQ, Artifact Registry cost](https://firebase.google.com/docs/functions/faq-and-troubleshooting)
