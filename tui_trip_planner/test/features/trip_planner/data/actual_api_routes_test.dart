import 'package:flutter_test/flutter_test.dart';
import 'package:tui_trip_planner/core/api/dio_configuration.dart';
import 'package:tui_trip_planner/core/result/data_state.dart';
import 'package:tui_trip_planner/features/trip_planner/data/api/api_client.dart';
import 'package:tui_trip_planner/features/trip_planner/data/repositories/trip_repository_impl.dart';
import 'package:tui_trip_planner/features/trip_planner/data/sources/remote/trip_source_remote.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/algorithms/cheapest_route_algorithm.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/route_result.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/usecases/get_cheapest_route_usecase.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/usecases/get_cities_usecase.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/usecases/get_connections_usecase.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/cubit/trip_planner_cubit.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/cubit/trip_planner_state.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/city_image.dart';

import '../../../../integration_test/fixtures/api_fixture.dart';

void main() {
  const finder = GetCheapestRouteUseCase(CheapestRouteAlgorithm());

  TripSourceRemote makeSource({bool failCities = false}) {
    final dio = createDio()
      ..httpClientAdapter = FixtureAdapter(
        (request) async => request.path == '/connections'
            ? fixtureJson(connectionsJson)
            : fixtureJson(citiesJson, failCities ? 503 : 200),
      );
    addTearDown(() => dio.close(force: true));
    return TripSourceRemote(ApiClient(dio));
  }

  final cases = <(String, String, List<String>, int?)>[
    ('London', 'Tokyo', ['Tokyo'], 220),
    ('Tokyo', 'London', ['London'], 200),
    ('London', 'Sydney', ['Tokyo', 'Sydney'], 320),
    ('London', 'Cape Town', ['Tokyo', 'Sydney', 'Cape Town'], 520),
    ('London', 'New York', ['New York'], 400),
    ('London', 'Los Angeles', ['New York', 'Los Angeles'], 520),
    ('Los Angeles', 'London', ['Tokyo', 'London'], 350),
    ('Tokyo', 'Porto', ['London', 'Porto'], 250),
    ('Sydney', 'Porto', ['Cape Town', 'London', 'Porto'], 1050),
    ('London', 'Porto', ['Porto'], 50),
    ('Porto', 'London', [], null),
    ('Porto', 'Tokyo', [], null),
    ('London', 'London', [], null),
  ];

  for (final (departure, destination, via, price) in cases) {
    test('actual API route $departure → $destination', () async {
      final connections = await makeSource().getConnections();
      final result = finder(
        departure: departure,
        destination: destination,
        connections: connections,
      );
      expect(result, isA<DataSuccess<RouteResult?>>());
      final route = (result as DataSuccess<RouteResult?>).data;
      if (price == null) {
        expect(route, isNull);
        return;
      }
      final found = route!;
      expect(found.totalPrice, price);
      expect(found.stopCount, via.length - 1);
      final path = [departure, ...via];
      expect(found.legs, [
        for (var i = 0; i < via.length; i++)
          connections.singleWhere(
            (leg) => leg.from == path[i] && leg.to == path[i + 1],
          ),
      ]);
      final first = connections.first;
      expect(first.fromCoordinate.latitude, 51.5285582);
      expect(first.fromCoordinate.longitude, -0.241681);
      expect(first.toCoordinate.latitude, 35.652832);
      expect(first.toCoordinate.longitude, 139.839478);
    });
  }

  test('city metadata URLs resolve using API configuration', () async {
    final tokyo = (await makeSource().getCities()).singleWhere(
      (city) => city.name == 'Tokyo',
    );
    expect(
      resolveCityImageUrl(tokyo.imageUrl, baseUrl: 'https://example.org/api/'),
      Uri.parse('https://example.org/assets/cities/tokyo.svg'),
    );
  });

  test('failed metadata keeps destination-only Porto selectable', () async {
    final repository = TripRepositoryImpl(source: makeSource(failCities: true));
    final cubit = TripPlannerCubit(
      getConnectionsUseCase: GetConnectionsUseCase(repository),
      getCitiesUseCase: GetCitiesUseCase(repository),
      getCheapestRouteUseCase: finder,
    );
    addTearDown(cubit.close);
    await cubit.loadData();
    expect(
      cubit.state.dataOrDefault.cities.every((city) => city.imageUrl.isEmpty),
      isTrue,
    );
    cubit.selectDeparture('Tokyo');
    cubit.selectDestination('Porto');
    expect(cubit.state.canSearch, isTrue);
    await cubit.findCheapestRoute();
    expect((cubit.state as TripPlannerRouteFound).route.totalPrice, 250);
  });
}
