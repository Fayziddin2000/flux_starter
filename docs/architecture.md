# Architecture

`flux_starter` follows Clean Architecture with three layers and unidirectional data flow.

## Layer responsibilities

### Domain (`lib/domain/`)

Pure Dart. No Flutter imports, no Dio, no JSON. Contains:

- **Entities** — immutable value objects (`Equatable`).
- **Repository interfaces** — abstract classes that the data layer implements.
- **Use cases** — single-responsibility callables that wrap repository calls and may compose multiple repositories.

The domain layer does not know how data is fetched, cached, or rendered.

### Data (`lib/features/data/`)

Implements the repository interfaces from the domain layer.

- **API services** — Retrofit-annotated abstract classes. Code generator builds `*.g.dart`.
- **Models (DTOs)** — `@JsonSerializable` classes that mirror the wire format. Each has a `toEntity()` method.
- **Repository implementations** — call the API service via `safeApiCall`, map the JSON to a model, and return `DataState<EntityType>`.

This layer translates infrastructure concerns (HTTP, JSON, exceptions) into domain concerns (entities, `DataState`).

### Presentation (`lib/features/presentation/`)

- **BLoCs / Cubits** — own UI state. Receive events, dispatch use cases, emit states.
- **Screens** — `StatelessWidget` or `StatefulWidget` that wrap a `BlocProvider` and a view.
- **Widgets** — reusable, presentation-only components.

Use BLoC when you have multiple events that produce overlapping states; use Cubit when state transitions are simple setter operations.

## Cross-cutting (`lib/core/`)

| Folder | Purpose |
|---|---|
| `di/` | GetIt service locator and module registration |
| `network/` | DioClient, interceptors, `safeApiCall` |
| `services/` | Long-lived services (TokenService, etc.) |
| `resources/` | `DataState<T>` sealed class |
| `usecase/` | `UseCase<T, P>` base class |
| `error/` | `Failure` types (domain-side error representation) |
| `constants/` | `ApiConstants` |

## Data flow

```
User taps button
  ↓
ProductsListScreen reads BLoC
  ↓
Adds ProductsLoadRequested event
  ↓
ProductsBloc handler
  ↓
GetProductsUseCase.call(params)
  ↓
ProductsRepository.getProducts(...)
  ↓
ProductsRepositoryImpl.safeApiCall(...)
  ↓
ProductsApiService.getProducts(...)  →  HTTP GET /products
  ↓
ProductModel.fromJson(...).toEntity()
  ↓
DataSuccess<List<ProductEntity>>
  ↓
ProductsBloc emits ProductsState(success, items)
  ↓
BlocBuilder rebuilds UI
```

## Why these choices

### Why `DataState<T>` and not `Either<Failure, T>`?

`DataState` (a sealed class with `DataSuccess` and `DataFailure`) avoids dragging in `dartz` / `fpdart` and produces clearer call sites with Dart 3 pattern matching:

```dart
switch (await useCase(params)) {
  case DataSuccess(:final data): // ...
  case DataFailure(:final message): // ...
}
```

### Why `safeApiCall` instead of a base repository?

A base class hides too much — readers can't see what's happening without jumping into the parent. `safeApiCall` is a free function: it leaves the call site readable while still removing duplication.

### Why GetIt and not Provider / Riverpod?

GetIt has zero ceremony for instantiating services from non-widget code (interceptors, repositories). BLoCs are still injected via `BlocProvider` so the widget tree drives lifecycles.

### Why no abstract `FlutterSecureStorage` wrapper?

`TokenService` already encapsulates storage. Wrapping `FlutterSecureStorage` further adds files without buying anything testable that `TokenService` doesn't already buy.

## Where to extend

- **Add a feature** — see the recipe in [README.md](../README.md#adding-a-new-feature).
- **Swap the API** — change `ApiConstants.baseUrl`, regenerate Retrofit clients with `dart run build_runner build`.
- **Add an interceptor** — register it in `DioClient.create` after `AuthInterceptor` and before `TalkerDioLogger`.
- **Add a language** — add an ARB file in `lib/l10n/`, append to `LocaleCubit.supported`, run `dart run intl_utils:generate`.
