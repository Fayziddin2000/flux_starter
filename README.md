# flux_starter

[![Flutter](https://img.shields.io/badge/Flutter-3.41+-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.11+-0175C2?logo=dart)](https://dart.dev)
[![CI](https://github.com/Fayziddin2000/flux_starter/actions/workflows/ci.yml/badge.svg)](https://github.com/Fayziddin2000/flux_starter/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Style: Lints](https://img.shields.io/badge/style-flutter__lints-blue)](analysis_options.yaml)

> Production-ready Flutter starter with **Clean Architecture**, **BLoC**, **GetIt**, **Retrofit**, and a re-usable `safeApiCall` pattern that removes ~80% of repository boilerplate.

## Why this exists

Most Flutter starters either give you Material counter-app boilerplate or jump straight into a fully-built sample app. `flux_starter` sits in the middle — a **template you fork** when starting a real project: opinionated infrastructure, one vertical-slice feature (products) wired end-to-end, and nothing that would force you to rip out brand-specific code.

If you've ever had a 50-file project where every repository repeats the same 30 lines of `try / DioException / DataFailed`, this is what fixes it.

## Screenshots

<p align="center">
  <img src="docs/screenshots/list.png" width="240" alt="Products list" />
  <img src="docs/screenshots/detail.png" width="240" alt="Product detail" />
  <img src="docs/screenshots/detail-alt.png" width="240" alt="Product detail (variant)" />
</p>

## Architecture

```mermaid
flowchart TD
  UI[UI / Widget] -- Event --> BLoC[BLoC / Cubit]
  BLoC -- call --> UC[UseCase]
  UC --> Repo[Repository interface]
  Repo -.implements.-> RepoImpl[RepositoryImpl]
  RepoImpl -- safeApiCall --> API[Retrofit API service]
  API -- HTTP --> Net[(dummyjson.com)]
  Net --> API
  API --> RepoImpl
  RepoImpl -- DataState&lt;T&gt; --> UC
  UC --> BLoC
  BLoC -- State --> UI
```

**Layers:**

- `lib/domain/` — entities, repository interfaces, use cases (no Flutter, no Dio)
- `lib/features/data/` — Retrofit services, JSON models, repository implementations
- `lib/features/presentation/` — BLoCs, screens, widgets
- `lib/core/` — DI container, network plumbing, base classes
- `lib/app/` — theme, locale, app shell
- `lib/config/router/` — auto_route configuration

See [docs/architecture.md](docs/architecture.md) for the long-form version.

## What's included

| Concern | Choice |
|---|---|
| State management | `flutter_bloc` (BLoC + Cubit) |
| DI | `get_it` (modular registration) |
| Networking | `dio` + `retrofit` |
| Routing | `auto_route` (typed, deep-link friendly) |
| Storage | `flutter_secure_storage` (tokens) + `shared_preferences` (prefs) |
| Logging | `talker_flutter` + dio logger |
| i18n | `intl_utils` (en, uz) |
| Codegen | `build_runner` (`*.g.dart`, `*.gr.dart`) |
| Testing | `flutter_test` + `mocktail` + `bloc_test` |

## Quick start

```bash
git clone https://github.com/Fayziddin2000/flux_starter.git
cd flux_starter
flutter pub get
dart run intl_utils:generate
dart run build_runner build
flutter run
```

## Adding a new feature

The vertical slice for `products/` is the canonical example. Mirror it for `<feature>`:

1. **Domain** — entity in `domain/entities/`, repo interface in `domain/repositories/`, use case(s) in `domain/usecases/`
2. **Data** — `@JsonSerializable` model in `features/data/models/`, `@RestApi` service in `features/data/data_sources/`, repository impl using `safeApiCall`
3. **Presentation** — BLoC in `features/presentation/bloc/<feature>/`, screen in `features/presentation/screens/`, widgets in `features/presentation/widgets/`
4. **DI** — register in `lib/core/di/injection_container.dart`
5. **Codegen** — `dart run build_runner build`

## The `safeApiCall` pattern

Repositories that follow the boilerplate-heavy `try { ... } on DioException catch (e) { return DataFailed(e); }` shape collapse to:

```dart
@override
Future<DataState<List<ProductEntity>>> getProducts({...}) {
  return safeApiCall(
    () => _api.getProducts(limit: limit, skip: skip),
    (json) => (json['products'] as List)
        .map((e) => ProductModel.fromJson(e).toEntity())
        .toList(),
  );
}
```

`safeApiCall` handles:
- Empty / non-JSON bodies
- Server-side error envelopes (`{ "error": { "message", "code" } }`)
- Dio timeout / connection errors
- HTTP status mapping (401 → session expired, 5xx → server error, etc.)

See [`lib/core/network/safe_api_call.dart`](lib/core/network/safe_api_call.dart).

## Testing

```bash
flutter test
flutter test --coverage
```

Tests cover: `safeApiCall` mappings, model parsing, repository (with mocked Retrofit), use case parameter forwarding, BLoC event → state transitions.

## License

MIT — see [LICENSE](LICENSE).
