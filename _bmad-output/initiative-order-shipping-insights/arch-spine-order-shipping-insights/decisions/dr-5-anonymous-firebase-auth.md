---
title: "DR-5: Anonymous Firebase Auth behind the mock login"
template: decision-record
version: 1.4.0
category: decisions
status: final
created: 2026-12-12
updated: 2026-12-12
---

# DR-5: Anonymous Firebase Auth behind the mock login

## Status

Accepted. The user decided on 2026-12-12, with Winston.

## Context

Firestore and Storage rules need a signed-in Firebase user to refuse strangers. Merchant login goes to the mock, and a real auth service is a spec non-goal. Every endpoint must authorize itself.

## Options considered

| Option | For | Against |
| --- | --- | --- |
| Anonymous Firebase Auth after mock login | Rules can require sign-in; no extra screens | Rules cannot tie a user to a merchant |
| Custom tokens with a `merchantId` claim from a Function | Real merchant isolation | About 2 to 3 hours more |
| No Firebase Auth, open rules | Least setup | Anyone with the project id can read and write |

## Decision

We will sign in to Firebase anonymously after the mock login succeeds, and the rules will require it (AD-5).

## Consequences

- Accepted limit: one signed-in app can read another merchant's remarks and statuses. The demo has one merchant. The README names this limit.
- Storage exports stay locked to the Firebase user that wrote them.
- Upgrade path: a `mintToken` Function returns a custom token with `merchantId`, and rules check that claim.
