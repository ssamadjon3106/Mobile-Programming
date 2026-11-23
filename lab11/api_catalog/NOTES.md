# Lab 11 Checkpoint Questions

## 1. Trace one product from the HTTP response to a row on screen: name every type it passes through (String, Map, Product, state) and the file where each step happens.

**Flow:**
1. **HTTP Response** (ProductApi._get): `String` → `jsonDecode()` → `Map<String, dynamic>`
2. **Model Creation** (Product.fromJson): `Map` → `Product` (lib/models/product.dart)
3. **API Layer** (ProductApi.getProducts): `Product` list inside `ProductPage` (lib/data/product_api.dart)
4. **State** (ProductsState): `ProductsLoaded` holds `List<Product>` (lib/cubit/products_state.dart)
5. **UI** (ProductsScreen): `Product` → `ListTile` with thumbnail, title, price, rating (lib/screens/products_screen.dart)

Each type ensures compile-time safety: response parsing happens once at the boundary, models are immutable, state is sealed.

## 2. Which errors can getProducts meet, and which state does the user see for each?

**Errors:**
- **HTTP 404/500** → `ApiException` → `ProductsError` state → error message + Retry button
- **Network timeout** (10s) → `TimeoutException` → `ProductsError` state → error message + Retry button
- **Invalid JSON** → `FormatException` → uncaught (app crash), handled via `_get()`
- **Connection refused** → `SocketException` → uncaught
- **Empty response** → parsed but `products: []` → `ProductsLoaded` with empty list → "No products" or blank screen

The timeout is enforced by `.timeout(Duration(seconds: 10))` in `_get()`.

## 3. When would you choose a Cubit and when a Bloc? Use your list and search as the examples.

**Cubit** (ProductsCubit, DetailsCubit): Simple state machine, function calls drive transitions
- **Products list**: load(), loadMore() — two sequential operations, no events to replay/test independently
- **Details**: load(id) — single async operation, no event sourcing needed
- Minimal boilerplate, easier to test with blocTest

**Bloc** (SearchBloc): Event-driven, user rapid interactions cancel old work
- **Search**: user types "p", then "ph", then "pho" — old queries must cancel before new ones start
- `SearchSubmitted('phone')` while `SearchSubmitted('p')` is loading → new one wins, old one is ignored
- Event sourcing lets us replay queries, test cancellation logic, decouple input from side effects

Rule: Cubit for sequential steps (load → then load more). Bloc for concurrent user events that need cancellation.

## 4. What does restartable() do, and what would the user see with the default transformer instead?

**restartable()** (not used in SearchBloc, but the pattern): cancels the previous event's Future if a new one arrives
- With `restartable()`: user types "p" then "ph" immediately → "p" query is cancelled, only "ph" result shown
- With `sequential()` (default): user types "p" then "ph" → both queries run in order, "p" result flashes, then "ph" replaces it

**Current SearchBloc uses `identical(_lastQuery, event)`** to simulate restartable:
- Stores `_lastQuery` and only emits if the event is still the most recent one
- Same effect: "ph" arrives before "p" completes → "p" result is ignored, only "ph" shown

For true event transformer use, would import `flutter_bloc/flutter_bloc.dart` and do:
```dart
on<SearchSubmitted>(_onSubmitted, transformer: restartable());
```

## 5. Why must widgets never call http.get or read a Map directly? Give two reasons.

**Reason 1 — Testability:**
- Tests replace `ProductApi` with `MockClient` returning fixed JSON
- If widget calls `http.get` directly, test must mock HTTP layer globally (messy)
- If widget reads `Map['price']` without `Product.fromJson()`, test must construct deeply nested JSON

**Reason 2 — Reusability & Maintainability:**
- Imagine API changes from `/products/1` to `/api/v2/products/1`; only `ProductApi` changes, all screens work unchanged
- If 10 screens each call `http.get`, must update all 10 when API path changes
- `Product` model hides field renames (server `price_usd` → local `price`); only `fromJson` changes

**Bonus — Type safety:** `Map` is untyped; accessing `json['rating'] as double` is fragile. `Product.rating` is checked at compile time.
