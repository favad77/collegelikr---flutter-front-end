# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository layout

The Flutter project lives at the **repo root** (this directory is the `flutter create` project itself — there is no `collegelinkr/` subdirectory).

- `lib/` — the Flutter application code.
- `collegelinkr_flutter_docs/` — the design/spec documentation for the app. **Treat this as the source of truth for how the app should be built.** It is generally ahead of the current code.

### Current implementation status

- `lib/main.dart` / `lib/app.dart` are wired up (`MaterialApp.router` with `AppRouter` + `AppTheme`) — past the counter-app scaffold.
- **Presentation layer is implemented for all 8 features** (`auth`, `dashboard`, `kyc`, `profile`, `colleges`, `leads`, `applications`, `billings`): pages, widgets, and BLoCs (events/states using `flutter_bloc` + `equatable`) exist under `lib/features/<name>/presentation/`.
- **Domain entities** exist for most features under `lib/features/<name>/domain/entities/`.
- `domain/repositories` (interfaces), `domain/usecases`, and the entire `data/` layer (`datasources`, `models`, `repositories`) are still **empty skeleton folders** — not yet implemented.
- `lib/core/{di, storage, network, errors, session, constants}` are still **empty** — DI (`get_it`/`injectable`), networking (`Dio`/`Retrofit`), secure storage, error/`Failure` types, and session timeout handling are not yet implemented. `lib/core/{router, theme, utils, widgets}` already have content.
- `pubspec.yaml` currently has UI-layer packages only: `flutter_bloc`, `go_router`, `equatable`, `google_fonts`, `pinput`, `url_launcher`, `intl`, `share_plus`, `file_picker`, `image_picker`, `video_player`, `chewie`, `flutter_svg`, `cached_network_image`. **Not yet added**: `dartz`, `get_it`/`injectable` (+ generators), `freezed`/`json_serializable`, `retrofit`/`dio`, `hive_flutter`, `flutter_secure_storage`, `http_certificate_pinning`, `bloc_test`/`mocktail`. Add these as the corresponding architecture pieces are implemented.

When implementing features, follow the structure and conventions in `collegelinkr_flutter_docs/` rather than what currently exists in `lib/` — but check existing presentation-layer code first since it's already substantially built and should be matched for consistency rather than redone.

## Commands

All commands run from the repo root:

- Install dependencies: `flutter pub get`
- Run the app (device/emulator must be available): `flutter run`
- Static analysis / lint: `flutter analyze`
- Run all tests: `flutter test`
- Run a single test file: `flutter test test/widget_test.dart`
- Code generation (once `build_runner`, `freezed`, `injectable_generator`, `retrofit_generator`, `json_serializable` are added per the architecture doc): `dart run build_runner build --delete-conflicting-outputs`
- Build release (with security hardening per `collegelinkr_flutter_docs/SECURITY.md`): `flutter build apk --obfuscate --split-debug-info=<path>` / `flutter build ios --obfuscate --split-debug-info=<path>`

## Architecture

Full details: `collegelinkr_flutter_docs/architecture/ARCHITECTURE.md`. Summary:

- **Pattern**: Clean Architecture, feature-first. Each feature under `lib/features/<name>/` has `data/` (datasources, models, repository impls), `domain/` (entities, repository interfaces, usecases), and `presentation/` (bloc, pages, widgets).
- **Features**: `auth`, `dashboard`, `kyc`, `profile`, `colleges`, `leads`, `applications`, `billings`.
- **Shared code** lives in `lib/core/`: `constants`, `errors`, `network`, `router`, `session`, `storage`, `theme`, `utils`, `widgets`, `di`.
- **State management**: `flutter_bloc`. One BLoC per feature (e.g. `AuthBloc`, `KycBloc`, `DashboardBloc`, `CollegesBloc`, `LeadsBloc`, `ApplicationsBloc`, `BillingsBloc`, `ProfileBloc`).
- **DI**: `get_it` + `injectable`, with `@module` providers per feature registering datasources → repositories → usecases.
- **Networking**: `Dio` + `Retrofit`, with an auth interceptor that injects the JWT, queues requests during token refresh on 401, and force-logs-out on refresh failure.
- **Navigation**: `go_router`. Bottom-nav tabs (Dashboard, Colleges, Leads, Applications, Billings) live in a `ShellRoute`; Profile and its sub-pages are outside the shell (no bottom nav).
- **Error handling**: every usecase returns `Either<Failure, T>` (`dartz`). UI never sees raw exceptions — BLoC maps `Failure` to error states.
- **Models**: `freezed` + `json_serializable`.
- **Local storage**: JWT/tokens in `flutter_secure_storage`; user prefs in `shared_preferences`; offline college listing cache in `hive_flutter`.
- **Testing**: `bloc_test` + `mocktail` for usecases/blocs/repositories; `flutter_test` for widgets; `integration_test` for end-to-end flows (login, lead pick, application).

### Per-feature docs

Each feature has a deep-dive doc with BLoC events/states, entities, business rules, and API endpoints in `collegelinkr_flutter_docs/features/<name>/<NAME>_FEATURE.md`. Corresponding screen wireframes/business rules are in `collegelinkr_flutter_docs/screens/`.

### Important cross-cutting frontend rules (from `collegelinkr_flutter_docs/README.md`)

1. Never call the backend directly from a widget — always go Widget → BLoC → UseCase → Repository.
2. Commission display defaults to the Consultant slab if member type is unassigned.
3. Aadhaar numbers must be masked in UI (e.g. `XXXX XXXX 1234`).
4. Lead phone/email are `null` in the Locked tab — never attempt to display them.
5. Closing-date checks are client-side — hide Generate/Copy/Share and show "Closed" once past the date.
6. Negative wallet balances are shown in red everywhere.
7. Revert countdowns are computed from `revertMarkedAt` client-side — no polling needed.
8. Invoice/Credit Note sharing uses `share_plus` (native share sheet), not an in-app viewer.
9. Tutorial video sharing is explicitly disabled in `ChewieController`.
10. T&C and Privacy Policy always open in the device browser via `url_launcher`.

## Security requirements

`collegelinkr_flutter_docs/SECURITY.md` is a detailed, mandatory security guide for this app (it handles KYC documents, Aadhaar/PAN, bank details, and payments). Key points to apply when writing related code:

- JWTs/refresh tokens go only through a single `SecureStorage` wrapper around `flutter_secure_storage` (`encryptedSharedPreferences: true`, `allowBackup="false"` on Android, `first_unlock_this_device` on iOS) — nothing else touches `flutter_secure_storage` directly.
- Auth interceptor must use an `_isRefreshing` flag + pending-request queue so concurrent 401s trigger only one refresh.
- 15-minute inactivity session timeout dispatches `SessionExpired` to `AuthBloc`.
- Certificate pinning via `http_certificate_pinning`; `badCertificateCallback` always returns false; cleartext traffic disabled on Android.
- Root/jailbreak detection blocks app launch before `main()` proceeds.
- `FLAG_SECURE` (or `no_screenshot`) on KYC, profile edit, payment info, and billing screens.
- Sensitive PII (Aadhaar, bank account, PAN, phone, email, IFSC) must use the masking formats defined in SECURITY.md and a `MaskedDataTile` with biometric reveal + 10s auto-hide.
- Logging only via an `AppLogger` wrapped in `assert()` — never log tokens, Aadhaar, PAN, bank details, or full request/response bodies.
- Validate the `/register` deep link `ref` param against `^COLKr\d{6}$`.
- File uploads (KYC) must validate size (≤5MB), extension, and magic bytes before any network call.
- Release builds: `--obfuscate --split-debug-info`, `minifyEnabled`/`shrinkResources` true, no hardcoded secrets.

## Other

- `.agents/workflows/security.md` mirrors `collegelinkr_flutter_docs/SECURITY.md` and is used as a security review workflow definition.
- `.mcp.json` configures a Figma MCP server (`figma-developer-mcp`) — use it to pull design data/images from Figma when implementing screens against the wireframes referenced in `collegelinkr_flutter_docs/screens/`.
