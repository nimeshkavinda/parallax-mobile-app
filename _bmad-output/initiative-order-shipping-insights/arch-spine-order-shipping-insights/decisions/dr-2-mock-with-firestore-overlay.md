---
title: "DR-2: Postman mock with a Firestore overlay"
template: decision-record
version: 1.4.0
category: decisions
status: final
created: 2026-12-12
updated: 2026-12-12
---

# DR-2: Postman mock with a Firestore overlay

## Status

Accepted. The user decided on 2026-12-12, with Winston.

## Context

REQ-01 asks for a Postman Mock Server or an equivalent. The mock cannot remember a new remark (E03-REQ-04) or a status change (E05-REQ-02). EXPERIENCE Flow 5 expects the order lists to show the new status after a push.

## Options considered

| Option | For | Against |
| --- | --- | --- |
| Mock for reads, Firestore overlay for status and remarks | Keeps the brief's Postman mock; changes persist; no extra host | Two read sources to merge |
| Small real server with a Postman collection | One source of truth | Half a day more and a host |
| Remarks only in memory | Least work | A new remark vanishes on refresh |

## Decision

We will read all data from the Postman mock. `OrdersRepository` will overlay live statuses from `orderStatus/{orderId}` and added remarks from `orders/{orderId}/remarks` (AD-3, AD-4).

## Consequences

- Easier: the mock stays simple and static, and the README can link it.
- Harder: the merge logic needs unit tests. My Orders tile counts come from the merged list, while Dashboard numbers stay as the mock gives them, so the two can differ after a push.
- Follow-up: the E03 story writes the merge and its tests.

## Confirmation

After a Postman status change, the order list shows the new chip on refresh. A new remark survives an app restart.
