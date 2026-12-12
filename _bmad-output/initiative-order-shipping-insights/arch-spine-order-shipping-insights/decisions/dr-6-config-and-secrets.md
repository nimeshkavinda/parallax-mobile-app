---
title: "DR-6: Config and secrets"
template: decision-record
version: 1.4.0
category: decisions
status: final
created: 2026-12-12
updated: 2026-12-12
---

# DR-6: Config and secrets

## Status

Accepted. The user decided on 2026-12-12, with Winston.

## Context

INV-5 says: "The repository shall contain no API keys, Firebase service credentials or private keys." The Firebase client config holds a client API key, so it falls under INV-5. Reviewers should still be able to clone and run the app. The app needs a mock URL, a Maps key and Firebase client config. The status Function needs a shared key.

## Options considered

| Item | Chosen | Alternative |
| --- | --- | --- |
| Mock URL, brand name | Gitignored `config/dev.json` via `--dart-define-from-file`, with a committed example | Hardcoded constant |
| Maps key | Gitignored `android/local.properties`, restricted to package and SHA-1 | Committed key |
| Firebase client config | Gitignored, with a committed `lib/firebase_options.example.dart`; the README walks through `flutterfire configure` | Committed, with INV-5 amended to exempt it |
| `STATUS_API_KEY` | Secret Manager and a gitignored Postman environment | Firebase ID token in Postman |

## Decision

We will keep the Maps key, `STATUS_API_KEY` and the Firebase client config out of git, and pass app config with `--dart-define-from-file` (AD-10). INV-5 stays as written. The user chose this on 2026-12-12, after an earlier answer was given on the wrong premise that INV-5 bans only service credentials and private keys.

## Consequences

- Harder: a reviewer who wants to run the app needs their own Firebase project, `flutterfire configure`, a Maps key and the mock URL. The README gives these steps. The interview demo runs on the user's machine, which has the real files.
- A secret scan of the repo should find nothing, with no false positives to explain.
- The Function fails closed: a missing secret returns 401.

