# TUI Mobility Hub Trip Planner

The TUI Mobility Hub Trip Planner is a Flutter app that loads flights and destination images from the supplied Mobility Hub API. It calculates the cheapest direct or connecting route on the device and shows the ordered itinerary, total price, and interactive route map together.

## Features

- Browse a horizontally swipeable carousel with city images from the API. Tap a card to preselect the destination.
- Choose departure and destination from the cities in the connection data, then swap them or search for the lowest-priced route.
- Review each flight leg and its price, the trip total, and the route in an interactive preview or fullscreen map.
- See dedicated loading, empty, error, and no-route states.

Implemented extras include pull-to-refresh, retry, travel-themed illustrations, English and German localization, system light and dark themes, and responsive layouts with large-text support and labeled controls.

## Getting started

Use Flutter stable with a bundled Dart SDK in the range `>=3.14.0 <4.0.0` (`^3.14.0` in `pubspec.yaml`). Install Python 3.9 or newer for the supplied API. Use Chrome for web, the Android SDK and an emulator for Android, or Xcode and an iOS simulator on macOS. Internet access is required to fetch uncached dependencies and load map tiles.

### Start the supplied API

From the repository root, start the standard-library server in a terminal and leave it running.

```bash
cd "TUI Challenge/api"
python3 simple_server.py
```

The server listens on port 8000 and includes CORS headers for local web development. The optional FastAPI server exposes the same endpoints. [Supplied API README](../TUI%20Challenge/api/README.md)

### Set up Flutter

From the repository root in a second terminal, run the following commands.

```bash
cd tui_trip_planner
flutter pub get
```

Use these commands when regenerating API, model, or localization sources after changes, or if the corresponding generated files are missing.

```bash
dart run build_runner build
flutter gen-l10n
```

### Run the app

Run the command for your target from `tui_trip_planner/`. If Flutter lists multiple devices, select the intended device with `-d`.

| Target | `API_BASE_URL` |
| --- | --- |
| Web, desktop, or iOS simulator | `http://localhost:8000` (default) |
| Android emulator | `http://10.0.2.2:8000` |
| Physical device | `http://192.168.1.20:8000` (example LAN address) |

**Web**

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```

**Android emulator**

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

**iOS simulator**

```bash
flutter run --dart-define=API_BASE_URL=http://localhost:8000
```

**Physical device**

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000
```

Replace the example address with the development machine’s LAN IP. Put the device and server on the same reachable network and allow access to port 8000. Allow local network access if iOS prompts. Use a device prepared for Flutter debug runs.

`API_BASE_URL` is the only app setting needed when the default address is unsuitable. Local HTTP is intended for debug development. Evaluation requires no map key, third-party account, currency setting, or production signing credentials.

## Architecture and technology

The app follows feature-first Clean Architecture. Route calculation and business rules are independent of the API and UI, so they can be tested in isolation.

```text
lib/
├── app/
├── config/
├── core/
├── features/
│   └── trip_planner/
│       ├── data/
│       ├── domain/
│       └── presentation/
├── l10n/
├── shared_widgets/
└── main.dart
```

- **Data** calls the API, parses and validates DTOs, and maps them to domain entities behind the repository contract.
- **Domain** owns the repository contract, use cases, immutable entities with value equality, and pure Dart route search.
- **Presentation** turns use-case results into explicit Cubit states for the screens and maps. The app root assembles dependencies with GetIt and provides the Cubit to the UI.

| Technology | Role |
| --- | --- |
| Flutter and Dart | Cross-platform UI and route calculation |
| Cubit via `flutter_bloc` and Freezed | State transitions, immutable models, and value equality |
| Dio, Retrofit, and `json_serializable` | HTTP, endpoint declarations, and typed JSON parsing |
| GetIt | Dependency registration and composition |
| `flutter_map` and `url_launcher` | Interactive maps and attribution link |
| `flutter_svg` | City and state illustrations |
| `flutter_localizations` and `intl` | English and German strings, plurals, and number formatting |
| `flutter_test`, `integration_test`, `bloc_test`, and `mocktail` | Unit, widget, golden, and integration coverage |

## API integration and errors

| Endpoint | Use |
| --- | --- |
| `GET /connections` | Directional flights with prices and coordinates. This response supplies the route graph and selectable cities. |
| `GET /cities` | City names and image URLs for the destination carousel. Relative image URLs resolve against `API_BASE_URL`. |

City metadata is optional so route planning remains available if that request fails. Missing or failed images show a placeholder. Connection network errors and malformed or invalid connection data produce a planner error. An empty dataset and an unreachable destination have separate UI states.

The HTTP client retries GET requests up to twice for connection, send, or receive timeouts. Users can also retry supported failures or pull to refresh. Framework and platform error handling is centralized and local.

## Cheapest-route algorithm

Dijkstra’s algorithm models cities as vertices and flights as directed edges with nonnegative integer prices. It repeatedly selects the unvisited city with the lowest known total, then relaxes its outgoing flights by updating any cheaper totals. Predecessor flights reconstruct the route in travel order. If the destination is unreachable, the app shows a no-route result.

Outgoing flights are sorted by destination and price. Equal-cost cities are visited in lexicographic order, and equal-cost alternatives retain the first predecessor. A linear scan of discovered cities keeps the implementation simple for the supplied dataset. With `V` cities and `E` flights, worst-case time is `O(V² + E log E)` including adjacency sorting, and space is `O(V + E)`.

| Supplied-data example | Cheapest itinerary | Total |
| --- | --- | ---: |
| London to Tokyo | London → Tokyo | 220 |
| London to Sydney | London → Tokyo → Sydney | 220 + 100 = 320 |

Prices use locale-aware digit grouping by default. The API supplies integer prices without a confirmed currency or minor-unit contract, so the default display preserves the integer values.

The Cubit starts the search asynchronously and discards stale results after a selection change or refresh. Flutter’s `compute` runs the search in a separate isolate on native platforms and on the current event loop on web. [Flutter compute documentation](https://api.flutter.dev/flutter/foundation/compute.html)

## Map visualization

The map uses flutter_map and OpenStreetMap tiles. It draws flight legs from the supplied coordinates, marks cities and intermediate stops, and fits the camera to the itinerary. Fullscreen mode supports map gestures and provides zoom buttons.

In both views, tap the bottom-right information icon to reveal **© OpenStreetMap contributors**, then tap the credit to open the copyright page. The initial icon-only state requires interaction to see the credit and does not meet the public tile server’s visible-attribution requirement. [OpenStreetMap Tile Usage Policy](https://operations.osmfoundation.org/policies/tiles/#2-attribution-and-licensing)

## Testing

Unit tests cover route finding against supplied and varied datasets, domain entities, DTO parsing and mapping, repository behavior, API errors, and Cubit transitions. Widget and golden tests cover planner interactions, error states, map attribution, and large-text layouts. The integration journey uses a fixture and disables tile loading while checking route lines and markers in both map views.

Test-driven regression work used a failing case for a top-level JSON array to guide the API parsing fix. The test now verifies that this payload produces a format error. Route tests also pin expected behavior for equal-cost and unreachable paths.

From `tui_trip_planner/`, run the following commands. Replace `DEVICE_ID` with a mobile device, emulator, or simulator ID shown by Flutter.

```bash
flutter analyze
flutter test
flutter devices
flutter test integration_test -d "DEVICE_ID"
```

### Optional browser integration and API smoke test

With a ChromeDriver that matches your Chrome installation, start `chromedriver --port=9515` in a separate terminal. From `tui_trip_planner/`, run the headless browser journey.

```bash
flutter drive -d web-server --driver=test_driver/integration_test.dart \
  --target=integration_test/trip_planner_journey_test.dart --driver-port=9515 \
  --headless --no-web-resources-cdn --browser-dimension=900x1000
```

To also check both real API endpoints, start the supplied server and append `--dart-define=RUN_LOCAL_API_SMOKE=true`. If running the smoke test on a device that cannot reach the default host address, also pass that target’s `API_BASE_URL`.

## Validation results

Verified with Flutter 3.50.1 stable and Dart 3.14.0.

| Check | Result |
| --- | --- |
| Static analysis | No issues found. |
| Unit, widget, and golden suite | 104 tests passed, including four golden comparisons. |
| Integration and local API smoke | The connecting-route journey and local API smoke test passed on headless Flutter and Chrome. The supplied server returned 9 connections, 7 city records, and all 7 city SVGs. |
| Android debug build | `flutter build apk --debug` produced an APK. |
| Web build | `flutter build web` produced the web bundle. |
| iOS build | The latest verification attempt was blocked by an Xcode `AssetCatalogSimulatorAgent` startup failure. iOS execution is unverified. |

## Production considerations

Before production deployment, use HTTPS endpoints, approve application identifiers and release signing, and confirm the API’s currency and price units. Review the map provider’s usage policy, including attribution and expected production traffic. Add remote crash reporting through Sentry or Firebase Crashlytics if required.

## Future improvements

- **City autocomplete (bonus):** Add searchable city fields with suggestions from `/connections` or `/cities` for easier selection.
- **UI animations (bonus):** Add subtle transitions between loading, route results, and error states for a smoother experience.
- **UI and asset improvements:** Refine responsive layouts, improve visual consistency, and reduce dependency on external city illustrations by providing better local fallback assets.
- **Map enhancements:** Add interactive flight-leg selection, clearer route markers, and improved map controls for exploring multi-leg journeys.
- **Offline support:** Cache flight connections and city metadata to allow users to explore previously loaded routes without network access.
