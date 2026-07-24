# Orders App — Flutter Developer Assignment

Authenticated, paginated "orders" list built against the DummyJSON test API,
using a Dio interceptor for auth and BLoC for state management.

## Architecture

```
lib/
  core/
    network/    Dio client + AuthInterceptor (token attach + refresh/retry)
    storage/    TokenStorage (flutter_secure_storage wrapper)
    di/         GetIt service locator
  features/
    auth/       data source + repository for POST /auth/login
    orders/     data/domain/presentation (BLoC) for GET /auth/carts
```

## How the requirements are met

- **Task A (login/storage):** `AuthRepositoryImpl.login` stores
  `accessToken`/`refreshToken` via `TokenStorage`, backed by
  `flutter_secure_storage` — never SharedPreferences, never memory-only.
- **Task B (interceptor):** `AuthInterceptor` attaches
  `Authorization: Bearer <token>` to every request except `/auth/login`.
  On a 401/403 it calls `POST /auth/refresh`, saves the new tokens, and
  retries the original request exactly once (guarded by a `retried` flag
  in `requestOptions.extra` to avoid infinite loops). Concurrent 401s are
  de-duped through a single shared `Completer` so only one refresh call
  fires. The token is never passed manually from the UI/BLoC.
- **Task C (data layer):** `OrdersRemoteDataSource` + `OrdersRepositoryImpl`
  fetch and map `GET /auth/carts` into `OrderModel`/`OrdersPage`.
- **Task D (BLoC):** `OrdersBloc` handles `OrdersStarted`,
  `OrdersLoadMore`, `OrdersRefreshed`, with states for initial, first-page
  loading, loaded (+ `hasMore`), loading-more, and error. `OrdersLoadMore`
  is a no-op if already loading or `hasMore == false`, which is what
  prevents duplicate requests from repeated scroll events.
- **Task E (UI):** `OrdersPage` listens to scroll position and dispatches
  `OrdersLoadMore` near the bottom; shows a full-page loader on first load,
  a footer spinner while loading more, an empty state, and an error state
  with retry (both full-page for first-load failures and inline for
  later-page failures).

## Assumptions / trade-offs

- DummyJSON's demo user (`emilys` / `emilyspass`) is hardcoded as the
  login trigger in `main.dart` since there's no login UI in scope — per
  the assignment, this step is setup, not the graded focus.
- Each `cart` object from `/auth/carts` is treated as an "order," using
  `id`, `total`, `discountedTotal`, `totalProducts`, `totalQuantity`.
- The 403 without a token is expected behavior (confirms the interceptor
  is required, not incidental) — verified manually by clearing
  `TokenStorage` and observing the request fail before the interceptor
  attaches a token.
- Pull-to-refresh (bonus) resets pagination to page 1 by re-dispatching
  through the same page-loading path used by `OrdersStarted`.
- Proactive token refresh (bonus) is not implemented — only reactive
  refresh-on-401/403, to keep the interceptor's surface area small and
  testable within scope.

## Running

```bash
flutter pub get
flutter run
flutter test
```