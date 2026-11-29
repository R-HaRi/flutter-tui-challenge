import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tui_trip_planner/core/error/failure.dart';
import 'package:tui_trip_planner/core/result/data_state.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/algorithms/cheapest_route_algorithm.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city_coordinate.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/flight_connection.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/route_result.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/repositories/trip_repository.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/usecases/get_cheapest_route_usecase.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/usecases/get_cities_usecase.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/usecases/get_connections_usecase.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/cubit/trip_planner_cubit.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/cubit/trip_planner_state.dart';

class MockTripRepository extends Mock implements TripRepository {}

void main() {
  late MockTripRepository repository;
  late TripPlannerCubit cubit;
  late RouteSearch runSearch;

  const coordinate = CityCoordinate(latitude: 1, longitude: 1);
  const connections = [
    FlightConnection(
      from: 'A',
      to: 'B',
      price: 10,
      fromCoordinate: coordinate,
      toCoordinate: coordinate,
    ),
  ];

  setUp(() {
    runSearch = (useCase, from, to, connections) async =>
        useCase(departure: from, destination: to, connections: connections);
    repository = MockTripRepository();
    when(repository.getConnections).thenAnswer(
      (_) async => const DataSuccess<List<FlightConnection>>(connections),
    );
    when(repository.getCities)
        .thenAnswer((_) async => const DataSuccess<List<City>>([]));
    cubit = TripPlannerCubit(
      getConnectionsUseCase: GetConnectionsUseCase(repository),
      getCitiesUseCase: GetCitiesUseCase(repository),
      search: (useCase, from, to, connections) =>
          runSearch(useCase, from, to, connections),
      getCheapestRouteUseCase: const GetCheapestRouteUseCase(
        CheapestRouteAlgorithm(),
      ),
    );
  });

  tearDown(() => cubit.close());

  blocTest<TripPlannerCubit, TripPlannerState>(
    'loads data and selects valid cities',
    build: () {
      when(() => repository.getCities()).thenAnswer(
        (_) async => const DataSuccess<List<City>>([
          City(name: 'B', imageUrl: '/assets/cities/b.svg'),
        ]),
      );
      return cubit;
    },
    act: (cubit) async {
      await cubit.loadData();
      cubit.selectDeparture('A');
      cubit.selectDestination('B');
    },
    expect: () => [
      isA<TripPlannerLoading>(),
      isA<TripPlannerLoaded>().having(
        (state) => state.data.availableCities,
        'availableCities',
        ['A', 'B'],
      ),
      isA<TripPlannerLoaded>().having(
        (state) => state.data.departure,
        'departure',
        'A',
      ),
      isA<TripPlannerLoaded>().having(
        (state) => state.data.destination,
        'destination',
        'B',
      ),
    ],
  );

  test(
    'retry recovers from a network failure and starts only one load',
    () async {
      final retryResult = Completer<DataState<List<FlightConnection>>>();
      when(() => repository.getConnections())
          .thenAnswer((_) async => const DataFailed(NetworkFailure()));
      await cubit.loadData();
      expect(
        cubit.state,
        isA<TripPlannerFailure>().having(
          (state) => state.failure,
          'failure',
          isA<NetworkFailure>(),
        ),
      );
      verify(() => repository.getConnections()).called(1);
      verify(() => repository.getCities()).called(1);

      when(() => repository.getConnections())
          .thenAnswer((_) => retryResult.future);
      final retry = cubit.retryLoad();
      await cubit.retryLoad();
      expect(cubit.state, isA<TripPlannerLoading>());
      retryResult.complete(const DataSuccess(connections));
      await retry;

      expect(cubit.state, isA<TripPlannerLoaded>());
      verify(() => repository.getConnections()).called(1);
      verify(() => repository.getCities()).called(1);
    },
  );

  blocTest<TripPlannerCubit, TripPlannerState>(
    'loads and calculates routes when city metadata fails',
    build: () {
      when(() => repository.getCities())
          .thenAnswer((_) async => const DataFailed<List<City>>(DataFailure()));
      return cubit;
    },
    act: (cubit) async {
      await cubit.loadData();
      cubit.selectDeparture('A');
      cubit.selectDestination('B');
      await cubit.findCheapestRoute();
    },
    expect: () => [
      isA<TripPlannerLoading>(),
      isA<TripPlannerLoaded>().having(
        (state) => state.data.cities.map((city) => city.imageUrl).toList(),
        'placeholder images',
        ['', ''],
      ),
      isA<TripPlannerLoaded>(),
      isA<TripPlannerLoaded>(),
      isA<TripPlannerRouteSearching>(),
      isA<TripPlannerRouteFound>().having(
        (state) => state.route.totalPrice,
        'totalPrice',
        10,
      ),
    ],
  );

  blocTest<TripPlannerCubit, TripPlannerState>(
    'ignores extra metadata and resolves duplicates deterministically',
    build: () {
      when(() => repository.getCities()).thenAnswer(
        (_) async => const DataSuccess<List<City>>([
          City(name: 'A', imageUrl: '/first.svg'),
          City(name: 'A', imageUrl: '/second.svg'),
          City(name: 'Extra', imageUrl: '/extra.svg'),
        ]),
      );
      return cubit;
    },
    act: (cubit) => cubit.loadData(),
    expect: () => [
      isA<TripPlannerLoading>(),
      isA<TripPlannerLoaded>()
          .having((state) => state.data.availableCities, 'availableCities', [
            'A',
            'B',
          ])
          .having(
            (state) => state.data.cities.first.imageUrl,
            'first image',
            '/first.svg',
          ),
    ],
  );

  test('refresh keeps valid selections and clears cities missing from the new graph', () async {
    await cubit.loadData();
    cubit.selectDeparture('A');
    cubit.selectDestination('B');

    await cubit.loadData();
    expect(cubit.state.dataOrDefault.departure, 'A');
    expect(cubit.state.dataOrDefault.destination, 'B');

    const refreshedConnections = [
      FlightConnection(
        from: 'A',
        to: 'C',
        price: 20,
        fromCoordinate: coordinate,
        toCoordinate: coordinate,
      ),
    ];
    when(repository.getConnections)
        .thenAnswer((_) async => const DataSuccess(refreshedConnections));
    await cubit.loadData();
    expect(cubit.state, isA<TripPlannerLoaded>());
    expect(cubit.state.dataOrDefault.departure, 'A');
    expect(cubit.state.dataOrDefault.destination, isNull);
  });

  test(
    'swapping cannot clear a refresh failure or re-enable stale search',
    () async {
      await cubit.loadData();
      cubit.selectDeparture('A');
      cubit.selectDestination('B');
      when(repository.getConnections)
          .thenAnswer((_) async => const DataFailed(NetworkFailure()));
      await cubit.loadData();

      final failed = cubit.state;
      expect(failed, isA<TripPlannerFailure>());
      expect(failed.canSwap, isFalse);
      cubit.swapCities();
      await cubit.findCheapestRoute();
      expect(cubit.state, same(failed));
      expect(cubit.state.canSearch, isFalse);
    },
  );

  test('older API response cannot overwrite a newer refresh', () async {
    final oldRequest = Completer<DataState<List<FlightConnection>>>();
    final newRequest = Completer<DataState<List<FlightConnection>>>();
    var requestCount = 0;
    when(() => repository.getConnections()).thenAnswer((_) {
      requestCount++;
      return requestCount == 1 ? oldRequest.future : newRequest.future;
    });

    final emissions = <TripPlannerState>[];
    final subscription = cubit.stream.listen(emissions.add);
    final firstLoad = cubit.loadData();
    final secondLoad = cubit.loadData();
    newRequest.complete(const DataSuccess<List<FlightConnection>>(connections));
    await secondLoad;
    oldRequest.complete(const DataSuccess<List<FlightConnection>>([]));
    await firstLoad;
    await subscription.cancel();

    expect(cubit.state, isA<TripPlannerLoaded>());
    expect(cubit.state.dataOrDefault.availableCities, ['A', 'B']);
    expect(emissions.whereType<TripPlannerEmpty>(), isEmpty);
  });

  test(
    'refresh completion keeps selections made while metadata is pending',
    () async {
      await cubit.loadData();
      cubit.selectDeparture('A');

      final metadata = Completer<DataState<List<City>>>();
      when(() => repository.getCities()).thenAnswer((_) => metadata.future);
      final refresh = cubit.loadData();
      cubit.selectDeparture('B');
      cubit.selectDestination('A');
      metadata.complete(const DataFailed(DataFailure()));
      await refresh;

      expect(cubit.state, isA<TripPlannerLoaded>());
      expect(cubit.state.dataOrDefault.departure, 'B');
      expect(cubit.state.dataOrDefault.destination, 'A');
    },
  );

  test(
    'invalid route data and valid disconnected cities produce distinct states',
    () async {
      const invalidConnections = [
        FlightConnection(
          from: 'A',
          to: 'B',
          price: -1,
          fromCoordinate: coordinate,
          toCoordinate: coordinate,
        ),
      ];
      when(() => repository.getConnections())
          .thenAnswer((_) async => const DataSuccess(invalidConnections));

      await cubit.loadData();
      cubit.selectDeparture('B');
      cubit.selectDestination('A');
      await cubit.findCheapestRoute();
      expect(
        cubit.state,
        isA<TripPlannerRouteFailure>().having(
          (state) => state.failure,
          'failure',
          isA<DataFailure>(),
        ),
      );

      when(() => repository.getConnections())
          .thenAnswer((_) async => const DataSuccess(connections));
      await cubit.loadData();
      await cubit.findCheapestRoute();
      expect(cubit.state, isA<TripPlannerNoRouteFound>());
      cubit.returnToPlanning();

      expect(cubit.state, isA<TripPlannerLoaded>());
      expect(cubit.state.dataOrDefault.departure, 'B');
      expect(cubit.state.dataOrDefault.destination, 'A');
    },
  );

  blocTest<TripPlannerCubit, TripPlannerState>(
    'finds a route and clears it after selection',
    build: () => cubit,
    act: (cubit) async {
      await cubit.loadData();
      cubit.selectDeparture('A');
      cubit.selectDestination('B');
      await cubit.findCheapestRoute();
      cubit.selectDestination('A');
    },
    expect: () => [
      isA<TripPlannerLoading>(),
      isA<TripPlannerLoaded>(),
      isA<TripPlannerLoaded>().having(
        (state) => state.data.departure,
        'departure',
        'A',
      ),
      isA<TripPlannerLoaded>().having(
        (state) => state.data.destination,
        'destination',
        'B',
      ),
      isA<TripPlannerRouteSearching>(),
      isA<TripPlannerRouteFound>().having(
        (state) => state.route.totalPrice,
        'totalPrice',
        10,
      ),
      isA<TripPlannerLoaded>().having(
        (state) => state.data.destination,
        'destination',
        'A',
      ),
    ],
  );

  blocTest<TripPlannerCubit, TripPlannerState>(
    'swaps valid cities and clears a previous route',
    build: () => cubit,
    act: (cubit) async {
      await cubit.loadData();
      cubit.selectDeparture('A');
      cubit.selectDestination('B');
      await cubit.findCheapestRoute();
      cubit.swapCities();
    },
    expect: () => [
      isA<TripPlannerLoading>(),
      isA<TripPlannerLoaded>(),
      isA<TripPlannerLoaded>().having(
        (state) => state.data.departure,
        'departure',
        'A',
      ),
      isA<TripPlannerLoaded>().having(
        (state) => state.data.destination,
        'destination',
        'B',
      ),
      isA<TripPlannerRouteSearching>(),
      isA<TripPlannerRouteFound>(),
      isA<TripPlannerLoaded>()
          .having((state) => state.data.departure, 'departure', 'B')
          .having((state) => state.data.destination, 'destination', 'A'),
    ],
  );

  blocTest<TripPlannerCubit, TripPlannerState>(
    'ignores invalid selections and same-city searches',
    build: () => cubit,
    act: (cubit) async {
      await cubit.loadData();
      cubit.selectDeparture('Unknown');
      cubit.selectDeparture('A');
      cubit.selectDestination('A');
      await cubit.findCheapestRoute();
    },
    expect: () => [
      isA<TripPlannerLoading>(),
      isA<TripPlannerLoaded>(),
      isA<TripPlannerLoaded>().having(
        (state) => state.data.departure,
        'departure',
        'A',
      ),
      isA<TripPlannerLoaded>().having(
        (state) => state.data.destination,
        'destination',
        'A',
      ),
    ],
  );
  test(
    'prevents duplicate searches and ignores results after selection changes',
    () async {
      final pending = Completer<DataState<RouteResult?>>();
      var calls = 0;
      runSearch = (_, _, _, _) {
        calls++;
        return pending.future;
      };
      await cubit.loadData();
      cubit.selectDeparture('A');
      cubit.selectDestination('B');
      final search = cubit.findCheapestRoute();
      expect(cubit.state, isA<TripPlannerRouteSearching>());
      expect(cubit.state.canSearch, isFalse);
      await cubit.findCheapestRoute();
      expect(calls, 1);
      cubit.selectDestination('A');
      pending.complete(const DataSuccess(null));
      await search;
      expect(cubit.state, isA<TripPlannerLoaded>());
      expect(cubit.state.dataOrDefault.destination, 'A');
    },
  );

  test('ignores a pending route result after refresh or disposal', () async {
    await cubit.loadData();
    cubit.selectDeparture('A');
    cubit.selectDestination('B');
    for (final shouldClose in [false, true]) {
      final pending = Completer<DataState<RouteResult?>>();
      runSearch = (_, _, _, _) => pending.future;
      final search = cubit.findCheapestRoute();
      if (shouldClose) {
        await cubit.close();
      } else {
        await cubit.loadData();
      }
      pending.complete(const DataSuccess(null));
      await search;
      expect(cubit.state, isNot(isA<TripPlannerNoRouteFound>()));
    }
  });

  test(
    'retries route calculation without reloading current selections or data',
    () async {
      final realSearch = runSearch;
      runSearch = (_, _, _, _) async => const DataFailed(UnknownFailure());
      await cubit.loadData();
      cubit.selectDeparture('A');
      cubit.selectDestination('B');
      await cubit.findCheapestRoute();
      expect(cubit.state, isA<TripPlannerRouteFailure>());

      runSearch = realSearch;
      await cubit.retrySearch();
      final route = (cubit.state as TripPlannerRouteFound).route;
      expect(
        (route.departure, route.destination, route.totalPrice),
        ('A', 'B', 10),
      );
      verify(repository.getConnections).called(1);
      verify(repository.getCities).called(1);
    },
  );
}
