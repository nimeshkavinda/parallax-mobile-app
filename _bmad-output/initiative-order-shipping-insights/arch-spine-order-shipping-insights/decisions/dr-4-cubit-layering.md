---
title: "DR-4: Cubit per feature over repositories"
template: decision-record
version: 1.4.0
category: decisions
status: final
created: 2026-12-12
updated: 2026-12-12
---

# DR-4: Cubit per feature over repositories

## Status

Accepted. The user decided on 2026-12-12, with Winston.

## Context

INV-3 requires business logic outside widgets. The brief suggests BLoC, MVC or MVVM, and names Bloc for state. The user comes from React Native and must explain the code at interview.

## Options considered

| Option | For | Against |
| --- | --- | --- |
| Cubit + repository + Dio, providers from `flutter_bloc` | Bloc family with little boilerplate; reads like a Zustand store | Less literal than event-based Bloc |
| Bloc with events | The pattern the brief names most directly | Event classes for every action, like Redux boilerplate |
| Riverpod | Popular and flexible | Not what the brief names |

## Decision

We will give each feature one or more Cubits that call repositories. Repositories call Dio, Firebase and local storage and return `Result` (AD-1, AD-2). We will wire them with `RepositoryProvider` and `BlocProvider`, with no `get_it`.

## Consequences

- Easier: Cubits test with `bloc_test` and `mocktail` fakes. Errors map to copy in one function.
- Harder: Cubits have no event log, so tracing a state change means reading method calls.
- A Cubit can become a Bloc later with the same state classes.
