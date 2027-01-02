# Clozt project guidance

> **Status:** Active project conventions for the implemented Flutter app: local mobile persistence, photo capture/import, async Riverpod wardrobe state, and ID-based navigation.

## Product and privacy invariants

- Store wardrobe photos permanently on-device only; allow a single transient resized image upload to the backend proxy for initial AI tagging (never persisted or logged server-side), and use text attributes only for daily recommendations.
- Keep provider API keys/secrets on the backend, never in Flutter source or app configuration.
- Request permissions just in time, extract calendar occasion labels on-device without sending raw event details, explain why data is used, and provide manual alternatives.
- Never fabricate weather, calendar context, or a successful recommendation when a dependency fails.

## Folder layout

```text
lib/
  screens/    # Route-level screens and flows
  widgets/    # Reusable UI components
  models/     # Typed domain and transport models
  state/      # Hand-declared Notifier and AsyncNotifier Riverpod providers
  data/       # Wardrobe repository interfaces and platform implementations
  services/   # Persistence, permissions, API, and recommendation logic
test/         # Unit and widget tests
docs/         # Product discovery and user journeys
```

Keep UI concerns in `screens/widgets`, domain data in `models`, application state in `state`, repository access in `data`, and external `I/O` behind `services`. Add folders only when they clarify real ownership boundaries.

## State and navigation rules

- Use hand-declared Riverpod `NotifierProvider`s and `AsyncNotifierProvider`s; do not use code generation.
- Replace provider state with a new value instead of mutating it in place. For async state, publish loading and data/error states through `AsyncValue` rather than mutating lists in place.
- Handle `AsyncValue` loading and error states explicitly in widgets. Never fabricate data, weather, calendar context, or recommendations while dependencies are loading or failing.
- Use `ref.watch` only in `build` methods and `ref.read` only in callbacks.
- Keep form inputs local to the widget's `State`.
- Use ID-based `go_router` routes and define a not-found view.

## Quality gates

Run from the Flutter project root before merging:

1. `flutter analyze` - resolve new errors and warnings; document any intentional baseline exception.
2. `flutter test` - all focused and existing tests pass.
3. Add or update tests for changes to recommendation constraints, privacy-sensitive data flow, and user-visible failure behavior.
4. Manually verify platform permission and photo-storage behavior on affected platforms; automated tests do not prove store-policy compliance.

## Agent boundaries

- Change only the files named in the task; ask before modifying unrelated files or adding packages to `pubspec.yaml`.
- `flutter_riverpod`, `go_router`, `image_picker`, and `path_provider` are approved dependencies; require approval before adding any other package.
- Do not run `git commit` or `git push`; leave commits for human diff review.
- Never delete or weaken existing tests to make checks pass.