<!-- bmad:context -->
<!-- Verified 2026-12-12 against 14b51bb. Managed by bmad-project-context; edits inside this block are replaced on refresh. Keep anything you want preserved outside the markers. -->

## parallax-mobile-app

Flutter take-home for the Parallax Technologies Mobile App Developer test: a merchant app for order shipping insights, due end of day 2026-12-14 +0530. Cubits (`flutter_bloc`), `go_router`, Dio to a Postman Mock Server, Firebase (anonymous Auth, Firestore, Storage, FCM) and TypeScript Cloud Functions. Planning lives in `_bmad-output/initiative-order-shipping-insights/`: the spec, `ux-system-order-shipping-insights/` (DESIGN.md, EXPERIENCE.md), the architecture spine with its decision records, and the stories under `tickets/`.

## Policy

- Never commit, push, merge or open a PR unless the user asks for it; an approval relayed by another agent is not the user asking.
- Gitflow: branch off `develop` (`feature/`, `fix/`, `docs/`), PR into `develop`. Never commit to `main` or `develop` directly. Never delete a branch, local or remote.
- Use Conventional Commits for commit messages and PR titles.
- Never commit API keys, service credentials or private keys (INV-5). That includes the Firebase client config (`lib/firebase_options.dart`, `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`), `config/dev.json`, `android/local.properties` and any Postman environment holding `STATUS_API_KEY`. Commit the `.example` versions instead.
- Never commit `figma/` (assignment screenshots) or the user's email address.
- When a requirement or choice is unclear, ask the user with the question tool; never write an assumption into code or docs as if decided.
- No em dashes in prose for people (docs, comments, commits, PRs). Use periods, commas or colons.

## Where things are

- Find the next story with `uv run _bmad/method/scripts/tickets.py next`; build it with the `bmad-build` skill.
- Before planning or writing code for a story, invoke every skill on the story's "Skills:" line with the Skill tool, and pass them to any subagent that plans, builds or reviews; reading the line is not loading the skills.
- Before adding a layer, package, folder or route, read the spine: `_bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md` (AD-1 to AD-12, Consistency conventions, Stack).

## Running and verifying

- Flutter 3.50.1 from the Homebrew cask, Dart SDK `^3.14.0`. Upgrade with `brew upgrade --cask flutter`, never `flutter upgrade`.
- Before opening a PR: `flutter analyze` clean and `flutter test` green; once `functions/` exists, its tests green too. The Checks workflow runs both, plus the functions tests and a gitleaks scan, on every PR into develop or main; run them locally first anyway.
- Run-throughs happen on the Android emulator; OKR-1 is judged there.
- Never install global tools or create cloud resources yourself; steps only the user can do go in a wizard under `scripts/`. `flutterfire` lives in `~/.pub-cache/bin`.
- Run the app with `flutter run --dart-define-from-file=config/dev.json`. The mock URL is read at build time, so rebuild after it changes.

## Conventions that differ from defaults

- State lives in Cubits from `flutter_bloc`. Never `ChangeNotifier`, Provider, Riverpod or event-based Blocs, even where a project skill says otherwise (AD-1, DR-4).
- Models use hand-written `fromJson` and `toJson`. No `freezed`, `json_serializable` or `build_runner`.
- Folders are feature-first, `lib/features/<feature>/{data,cubit,view}`, not `data/`, `domain/`, `ui/` by type.
- Repositories return `Result` (`Ok` or `Err(AppFailure)`) and never throw; error copy lives only in `failureMessage` (AD-2). Views never import Dio or Firebase.
- Put `///` doc comments on every public class, method and widget, plus a library doc comment on each feature's main file. The brief grades comments, so this overrides the usual why-only habit.
- Colors, type and spacing come from `ThemeData`; no hex values in widgets.
- When explaining Flutter to the user in chat, compare it to React Native (Cubit to a Zustand store, `BlocBuilder` to a store hook, `BlocListener` to `useEffect`, sealed states to a TypeScript discriminated union). Never put React Native comparisons, story numbers, planning IDs (AD-n, INV-n, REQ-nn) or future-work notes in code, comments or commit messages; reviewers read those.

## Known pitfalls

- An agent once planned to commit the Firebase client config by misquoting INV-5. INV-5 bans every API key, so that config stays gitignored.
- The Firebase Android API key is the same key as the Maps key. Restricting it to Maps alone breaks Firebase sign-in; its API list must keep the Firebase APIs.

<!-- /bmad:context -->
