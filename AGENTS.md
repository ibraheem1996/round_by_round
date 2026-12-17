# Round by Round — Agent Instructions

## 1. Mandatory Maintenance
- These are **binding project-wide rules**, not a progress log. Before planning or editing, check this file against approved decisions and actual project conventions. Correct outdated or missing rules immediately when permitted; otherwise report what needs updating and why.
- After a task, update this file **only** when an approved, durable rule affecting future agents has been added or changed (e.g., a shared responsive system, theming convention, architecture boundary, or verification policy). Record the decision in the appropriate contract first.
- **Replace, don't accumulate:** revise existing rules instead of appending task notes. Never store current phases, blockers, completed/pending features, transient issues, or facts that belong in `PROJECT_STATUS.md` or implementation files.
- End **every response** with exactly one file status: `AGENTS.md: Up to date`, `AGENTS.md: Updated`, or `AGENTS.md: Update required` (include the reason if not updated). Do not claim `Updated` unless the file was actually edited.

## 2. Sources of Truth
- `Project docs/GYM_TRACKER_V1_PRODUCT_CONTRACT.md` — approved product behavior and scope.
- `Project docs/GYM_TRACKER_V1_TECHNICAL_CONTRACT.md` — approved technical decisions.
- `Project docs/PROJECT_STATUS.md` — concise snapshot of current progress, active work, and blockers; **not** a source of new requirements. Read it when present and keep it accurate after material progress or a verified status change. Replace stale entries, never append a changelog; if absent, report it rather than inventing facts.
- Read only task-relevant contract sections and dependencies. Never turn pending choices into decisions or silently override contracts. Product and technical contracts are living documents. Update the relevant contract in place when an approved decision changes requirements.

## 3. Engineering Rules
- Before writing, changing, or reviewing any Dart code anywhere in the project, including tests, read and follow [`$dart-flutter-readability`](/Users/ibraheem_alhin/.agents/skills/dart-flutter-readability/SKILL.md). Read its required references in full before working on the code.
- Use FVM and the approved stack: feature-first pragmatic clean architecture, Cubit, `get_it` + `injectable`, and `go_router`.
- Keep route groups and the guard in `app/navigation/`, with `app_router.dart` assembling the route tree and applying the app-wide guard. Limit route page composition to dependency initialization and wiring providers to pages. Keep display-data preparation in Presentation and business logic in its owning layer. Route providers own their Cubits and remount account-bound state when the UID changes.
- Presentation and Cubits depend on backend-agnostic contracts and models; Firebase, Firestore, and other provider-specific details remain inside Data implementations.
- Use `ExerciseDefinitionReader` to resolve exercise references for a given UID outside the library. Give presentation the full `ExerciseDefinition` and let the consuming widget choose display values. Keep `ExerciseCatalogCubit` scoped to the library and picker. Preserve exercise order and reference each definition by its unique `exerciseId` within the routine. Keep planned values with the reference and resolve set fields from the definition’s tracking type. Strength and cardio share the ordered set lifecycle. Store distance in meters and keep activity for classification.
- Bootstrap configures the Core Crashlytics service after Firebase. Enable reporting only in Release and preserve Flutter and Dart error handlers in Debug. Report handled errors explicitly with privacy-safe technical details. See the technical contract.
- Use the shared TrainingDatabase in Drift. Feature LocalDataSources own their queries and atomically enqueue full user changes with local saves. Keep mapping with the owning feature and provider details in Data. SyncService owns training push, incremental pull, session, and retry. Register each collection and its local apply callback in Bootstrap. Keep a collection’s checkpoint when pull skips an invalid document or protects a pending or blocked local change. Apply confirmed cloud tombstones atomically with removal of their outbox entry. Pull may repair an existing routine outbox payload and renew its revision when a confirmed custom exercise deletion removes a reference. Preserve the outbox status and other edits, and never create a new outbox entry during Pull. MainApp starts and stops the shared reachability monitor with the app lifecycle. See the technical contract for policies. Only “حسابي” may surface sync status.
- In database queries and filters, call the table parameter `table` or use its table name. Name stored records by what they represent, such as `storedRoutine` or `pendingChange`. Avoid `row`, `rows`, and the `Row` suffix in storage and query identifiers.
- Use approved Stitch designs for colors, visual identity, composition, and imagery. Treat HTML measurements as guidance and adapt semantic typography and layout to locale, text scaling, and local content constraints.
- For any Flutter UI or widget change, you must use `$responsive-ui` and the app's shared responsive system. Use `AppWindowClass` and `AppResponsiveValue` for window decisions, and `AppPageFrame` or `AppSafeArea` with `AppScreenInsets` for safe areas and constraint-based padding across supported orientations.
- Use the shared `AppBarTheme` for backgrounds that match the scaffold and stay stable during scroll, title alignment and typography, and adaptive icon sizing. Override individual properties only when a page needs distinct behavior.
- Let filled and outlined buttons inherit their corner shape from the app theme. Define shared corner radii in `AppRadius` and preserve intentional local shapes.
- Reuse shared design roles only when their purpose and behavior match. If a needed shared role is missing, add a named static member to the owning group (`AppIconSizes`, `AppRadius`, or `AppSpacing`) or a semantic getter in `AppTypography`. Keep feature-specific layout values with their feature.
- Keep `main()` to one line that starts the app. Put logic, initialization, and callbacks outside it.
- Use built-in widget accessibility. Do not add explicit `Semantics` wrappers.
- Do not use `debugPrint` or direct console printing in application code.
- Keep UI components in their owning feature. Extract them to Shared only when actual reuse across features or a clear cross-feature responsibility warrants it. Use the shared AppReorderableSliverList for compact exercise ordering across editors. The owning editor controls entry, completion, folding, and draft updates. Reuse the shared Superset badge below exercise names, including compact reorder mode. Move exercises individually regardless of membership.
- Use Freezed for Cubit states and immutable data models. Declare state variants with Freezed factories on an abstract class and generate the implementations with build_runner. In Routines, keep each Cubit and its State in separate files under `features/routines/presentation/cubit/`.
- Add only needed files, packages, and abstractions. Do not hand-edit generated code.
- Use `fvm flutter` / `fvm dart`; run relevant formatting, analysis, and tests. Report actual verification results and limitations.

## 4. Workflow
- Inspect relevant code, Git status, and existing patterns before changes; preserve unrelated work and stay within the task scope.
- Save written implementation plans under `Project docs/plans/`. Do not create a plan for trivial work unless requested.
- Do not edit or push directly to `main`; use a working branch and a reviewed Pull Request. This rule does not replace GitHub branch protection.
- Review the diff and verification results after changes; then maintain the contracts, `PROJECT_STATUS.md`, and this file **only where their respective responsibilities require it**.
