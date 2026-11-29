import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/app/app.dart';
import 'package:tui_trip_planner/core/api/dio_configuration.dart';
import 'package:tui_trip_planner/features/trip_planner/data/api/api_client.dart';
import 'package:tui_trip_planner/features/trip_planner/data/repositories/trip_repository_impl.dart';
import 'package:tui_trip_planner/features/trip_planner/data/sources/remote/trip_source_remote.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/algorithms/cheapest_route_algorithm.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/usecases/get_cheapest_route_usecase.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/usecases/get_cities_usecase.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/usecases/get_connections_usecase.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/cubit/trip_planner_cubit.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/route_map.dart';

import 'fixtures/api_fixture.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('plans a connecting route and returns from the fullscreen map', (
    tester,
  ) async {
    final platform = tester.binding.platformDispatcher;
    platform.localesTestValue = const [Locale('en')];
    addTearDown(platform.clearLocalesTestValue);
    final requests = <String>[];
    final dio = createDio()
      ..httpClientAdapter = FixtureAdapter((options) async {
        requests.add(options.path);
        return switch (options.path) {
          '/connections' => fixtureJson(connectionsJson),
          '/cities' => fixtureJson(
            citiesJson.replaceAll(RegExp(r'/assets/cities/[^"]+'), ''),
          ),
          _ => fixtureJson('{}', 404),
        };
      });
    addTearDown(() => dio.close(force: true));
    final repository = TripRepositoryImpl(
      source: TripSourceRemote(ApiClient(dio)),
    );
    Future<void> settle() async {
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    await tester.pumpWidget(
      App(
        showMapTiles: false,
        createPlanner: () => TripPlannerCubit(
          getConnectionsUseCase: GetConnectionsUseCase(repository),
          getCitiesUseCase: GetCitiesUseCase(repository),
          getCheapestRouteUseCase: const GetCheapestRouteUseCase(
            CheapestRouteAlgorithm(),
          ),
        ),
      ),
    );
    await settle();
    expect(requests, unorderedEquals(['/connections', '/cities']));

    final page = find.byType(ListView).first;
    Future<void> reveal(Finder finder) async {
      await tester.scrollUntilVisible(
        finder,
        135,
        scrollable: find
            .descendant(of: page, matching: find.byType(Scrollable))
            .first,
      );
      await settle();
    }

    Future<void> selectCity(String field, String city) async {
      final dropdown = find.widgetWithText(
        DropdownButtonFormField<String>,
        field,
      );
      await reveal(dropdown);
      await tester.tap(dropdown);
      await settle();
      await tester.tap(find.text(city).hitTestable().last);
      await settle();
    }

    await selectCity('From', 'London');
    await selectCity('To', 'Sydney');
    final search = find.text('Find Cheapest Route');
    await reveal(search);
    await tester.tap(search);
    await settle();
    expect(find.text('320'), findsWidgets);

    final firstLeg = find.text('London → Tokyo');
    final secondLeg = find.text('Tokyo → Sydney');
    await reveal(secondLeg);
    expect(
      tester.getTopLeft(firstLeg).dy,
      lessThan(tester.getTopLeft(secondLeg).dy),
    );

    final expand = find.byTooltip('Expand route map');
    await reveal(expand);
    final map = find.byType(FlutterMap);
    void expectOfflineGeometry() {
      final layers = tester.widget<FlutterMap>(map).children;
      expect(layers.whereType<TileLayer>(), isEmpty);
      expect(
        tester.widget<RouteLineLayer>(find.byType(RouteLineLayer)).legs,
        hasLength(2),
      );
      expect(layers.whereType<MarkerLayer>().single.markers, hasLength(5));
    }

    expectOfflineGeometry();
    await tester.tap(expand);
    await settle();
    expect(find.text('Route Map'), findsOneWidget);
    expectOfflineGeometry();

    await tester.tap(find.byTooltip('Back to trip planner'));
    await settle();
    expect(find.text('Cheapest Route Found'), findsOneWidget);
    for (final (field, city) in [('From', 'London'), ('To', 'Sydney')]) {
      final dropdown = find.widgetWithText(
        DropdownButtonFormField<String>,
        field,
      );
      expect(tester.state<FormFieldState<String>>(dropdown).value, city);
    }
  });
  if (const bool.fromEnvironment('RUN_LOCAL_API_SMOKE')) {
    testWidgets(
      'loads connections and city metadata from the local development server',
      (tester) async {
        final dio = createDio();
        addTearDown(dio.close);
        final source = TripSourceRemote(ApiClient(dio));
        final connections = await source.getConnections();
        final cities = await source.getCities();
        expect(connections, hasLength(9));
        expect(cities, hasLength(7));
        expect(cities.every((city) => city.imageUrl.endsWith('.svg')), isTrue);
      },
    );
  }
}
