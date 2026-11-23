# TUI Mobility Hub - Trip Planner

A Flutter trip planner for the supplied TUI Mobility Hub API. It loads flight
connections and optional city metadata, finds the cheapest route on the device,
and shows the ordered itinerary and route on an OpenStreetMap map.

## Architecture

The project follows feature-first Clean Architecture.

- `app/` wires dependencies with GetIt and configures the Material application.
- `config/` centralizes API settings, the Material theme, and the style guide.
- `core/` contains the shared Dio setup, Retrofit client, and exception mapper.
  Typed results are shared across data, domain, and presentation.
  `IRepositoryImpl` defines the source and optional cache contract.
- `features/trip_planner/domain/` contains immutable entities, the repository
  contract, use cases, and Dijkstra implementation.
- `features/trip_planner/data/` contains DTOs, generated JSON parsing,
  entity mappers, the remote data source, and the repository implementation.
- `features/trip_planner/presentation/` contains the Cubit, Freezed state,
  planner screen, and fullscreen map. `shared_widgets/` contains reusable
  presentation controls.

The repository translates technical exceptions into typed failures. The Cubit
manages loading, city selections, route search, and the resulting UI states.

## Technology decisions

- **Cubit + Freezed** for state transitions and immutable state models with
  generated equality and `copyWith`.
- **Dio + Retrofit** for shared HTTP configuration and typed API endpoints.
- **json_serializable** for generated JSON parsing.
- **GetIt** to wire replaceable, constructor-injected dependencies.
- **flutter_map + latlong2** to render route polylines from coordinates.
- **flutter_svg** to display API-provided city illustrations.

## Cheapest route

The graph uses adjacency lists of directed flights weighted by integer prices.
Dijkstra scans the known prices for the cheapest unvisited city, then updates
the prices and preceding flights for any cheaper routes it finds. It stops when
it selects the destination or runs out of reachable cities. Following the
preceding flights backward and reversing the legs builds the ordered itinerary.

DTO mapping rejects negative prices and invalid coordinates. The algorithm also
skips those edges if called directly and returns no route for identical endpoints.
Outgoing flights are sorted by destination and price. The scan breaks price
ties alphabetically by city name, and equal-price alternatives keep the first
preceding flight selected.

For `V` cities and `E` flight connections, the route search takes `O(V² + E)`
time and sorting the adjacency lists takes up to `O(E log E)`. Overall time is
`O(V² + E log E)` and space is `O(V + E)`. The simple scan is easy to follow
and suits the challenge's small dataset.

## Start the API

From the repository root, start either backend on port 8000. The standard
library server needs only Python 3.

```bash
cd "TUI Challenge/api"
python3 simple_server.py
```

For FastAPI, create a fresh virtual environment and install the pinned
dependencies.

```bash
cd "TUI Challenge/api"
python3 -m venv .venv-local
source .venv-local/bin/activate
python -m pip install -r requirements.txt
uvicorn main:app --reload --port 8000
```

## Flutter setup and run

Ensure Flutter is installed on the **stable channel** and the bundled Dart SDK
satisfies `^3.14.0` as specified in `pubspec.yaml`.

### 1. Verify Flutter installation

```bash
flutter channel
flutter --version
```

### 2. Install dependencies and generate code

From the repository root:

```bash
cd tui_trip_planner
flutter clean
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

These commands clean previous build artifacts, install dependencies, and generate
the required Freezed, Retrofit, and JSON serialization files.

### 3. Run the application

Ensure the local API is running on port `8000` before launching the Flutter
application.

**Web (Chrome):**

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```

**Android emulator:**

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

**Physical Android device:**

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000
```

For physical devices, replace the example IP address with your development
machine's LAN IP and ensure both devices are connected to the same network.

When using Uvicorn, start the API with `--host 0.0.0.0` to allow LAN connections.

The splash screens and launcher icons are bundled as native Android and iOS
resources, so no additional asset-generation commands are required.

## Testing

The project includes automated tests covering core business logic, data parsing,
error handling, state management, and key user interactions.

- **Route-finding unit tests:** Verify direct and multi-leg routes, cheapest-price
  selection, directed connections, cycles, equal-cost alternatives, invalid
  connections, and unreachable destinations.
- **Data parsing tests:** Validate DTO-to-domain mapping, malformed API responses,
  missing fields, invalid prices, and geographic coordinates.
- **Repository and API tests:** Verify successful responses, HTTP errors, network
  failures, timeouts, and malformed data using mocked dependencies and a
  controlled HTTP adapter.
- **Cubit tests:** Verify loading, route calculation, city selection, retry
  behavior, refresh handling, and state transitions.
- **Widget tests:** Cover destination carousel interactions, city selection, route
  results, itinerary ordering, map navigation, error recovery, and pull-to-refresh.

Tests use `flutter_test`, `bloc_test`, and `mocktail` to validate expected behavior
without requiring a running backend. For behavior changes, start with a focused
failing test and run the full suite to check for regressions.

### Validation

Run the following commands from the Flutter project directory:

```bash
flutter analyze
flutter test
```

**Validation results:**

- `flutter analyze` — Passed (no issues found).
- `flutter test` — Passed (all tests passed).

## Trade-offs and limitations

- Prices are integer units with no assumed currency.
- The API is a local development service. Android's debug manifest enables
  cleartext HTTP for this setup.
- OpenStreetMap requires network access for map tiles.
- Equal-cost alternatives are resolved consistently rather than by
  minimum-stop-count preference.

## Improvements with more time

- **City autocomplete (bonus):** Add searchable city fields with suggestions from `/connections` or `/cities` for easier selection.
- **UI animations (bonus):** Add subtle transitions between loading, route results, and error states for a smoother experience.
- **UI and asset improvements:** Refine responsive layouts, improve visual consistency, and reduce dependency on external city illustrations by providing better local fallback assets.
- **Map enhancements:** Add interactive flight-leg selection, clearer route markers, and improved map controls for exploring multi-leg journeys.
- **Offline support:** Cache flight connections and city metadata to allow users to explore previously loaded routes without network access.
