import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tui_trip_planner/core/error/failure.dart';
import 'package:tui_trip_planner/core/result/data_state.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/flight_connection.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/route_result.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/usecases/get_cheapest_route_usecase.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/usecases/get_cities_usecase.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/usecases/get_connections_usecase.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/cubit/trip_planner_state.dart';

typedef RouteSearch = Future<DataState<RouteResult?>> Function(
  GetCheapestRouteUseCase useCase,
  String departure,
  String destination,
  List<FlightConnection> connections,
);

typedef _SearchInput = (
  GetCheapestRouteUseCase,
  String,
  String,
  List<FlightConnection>,
);

DataState<RouteResult?> _runSearch(_SearchInput input) =>
    input.$1(departure: input.$2, destination: input.$3, connections: input.$4);

Future<DataState<RouteResult?>> _computeSearch(
  GetCheapestRouteUseCase useCase,
  String departure,
  String destination,
  List<FlightConnection> connections,
) => compute(_runSearch, (useCase, departure, destination, connections));

class TripPlannerCubit extends Cubit<TripPlannerState> {
  TripPlannerCubit({
    required this.getConnectionsUseCase,
    required this.getCitiesUseCase,
    required this.getCheapestRouteUseCase,
    this.search = _computeSearch,
  }) : super(const TripPlannerState.initial());

  final GetConnectionsUseCase getConnectionsUseCase;
  final GetCitiesUseCase getCitiesUseCase;
  final GetCheapestRouteUseCase getCheapestRouteUseCase;

  final RouteSearch search;

  int _loadGeneration = 0;
  int _searchGeneration = 0;

  /// Loads connections and cities while preventing stale refresh responses.
  Future<void> loadData() async {
    if (isClosed) return;
    final loadGeneration = ++_loadGeneration;
    ++_searchGeneration;
    emit(TripPlannerState.loading(data: state.dataOrDefault));

    final connectionsFuture = getConnectionsUseCase();
    final citiesFuture = getCitiesUseCase();
    final connectionResult = await connectionsFuture;
    if (isClosed || loadGeneration != _loadGeneration) return;

    final List<FlightConnection> connections;
    switch (connectionResult) {
      case DataSuccess(data: final value):
        connections = value;
      case DataFailed(:final failure):
        emit(
          TripPlannerState.failure(failure: failure, data: state.dataOrDefault),
        );
        return;
    }
    if (connections.isEmpty) {
      emit(const TripPlannerState.empty());
      return;
    }

    final cityResult = await citiesFuture;
    if (isClosed || loadGeneration != _loadGeneration) return;

    final cities = switch (cityResult) {
      DataSuccess<List<City>>(data: final value) => value,
      DataFailed<List<City>>() => const <City>[],
    };

    final names = <String>{};
    for (final connection in connections) {
      names.add(connection.from);
      names.add(connection.to);
    }
    final sortedNames = names.toList()..sort();
    final cityByName = <String, City>{};
    for (final city in cities) {
      cityByName.putIfAbsent(city.name, () => city);
    }
    final mergedCities = sortedNames
        .map((name) => cityByName[name] ?? City(name: name, imageUrl: ''))
        .toList(growable: false);

    final previousData = state.dataOrDefault;
    final departure =
        previousData.departure != null &&
            sortedNames.contains(previousData.departure)
        ? previousData.departure
        : null;
    final destination =
        previousData.destination != null &&
            sortedNames.contains(previousData.destination)
        ? previousData.destination
        : null;

    final data = TripPlannerData(
      connections: listEquals(connections, previousData.connections)
          ? previousData.connections
          : List.unmodifiable(connections),
      cities: listEquals(mergedCities, previousData.cities)
          ? previousData.cities
          : List.unmodifiable(mergedCities),
      availableCities: listEquals(sortedNames, previousData.availableCities)
          ? previousData.availableCities
          : List.unmodifiable(sortedNames),
      departure: departure,
      destination: destination,
    );
    emit(TripPlannerState.loaded(data: data));
  }

  /// A second tap on an old retry button cannot start another load.
  Future<void> retryLoad() async {
    if (state is TripPlannerFailure || state is TripPlannerEmpty) {
      await loadData();
    }
  }

  void selectDeparture(String city) => _selectCity(city, departure: true);

  void selectDestination(String city) => _selectCity(city, departure: false);

  void _selectCity(String city, {required bool departure}) {
    final current = state;
    final data = current.dataOrDefault;
    if (!current.canSelect ||
        !data.availableCities.contains(city) ||
        city == (departure ? data.departure : data.destination)) {
      return;
    }
    ++_searchGeneration;
    final updated = departure
        ? data.copyWith(departure: city)
        : data.copyWith(destination: city);
    emit(
      current is TripPlannerLoading
          ? TripPlannerState.loading(data: updated)
          : current is TripPlannerFailure
          ? TripPlannerState.failure(failure: current.failure, data: updated)
          : TripPlannerState.loaded(data: updated),
    );
  }

  void swapCities() {
    if (!state.canSwap) return;
    final data = state.dataOrDefault;
    final departure = data.departure;
    final destination = data.destination;

    ++_searchGeneration;
    emit(
      TripPlannerState.loaded(
        data: data.copyWith(departure: destination, destination: departure),
      ),
    );
  }

  /// Returns to the planner while keeping the current city selections.
  void returnToPlanning() {
    if (state is! TripPlannerNoRouteFound) return;
    ++_searchGeneration;
    emit(TripPlannerState.loaded(data: state.dataOrDefault));
  }

  Future<void> retrySearch() async {
    if (state is TripPlannerRouteFailure) await findCheapestRoute();
  }

  Future<void> findCheapestRoute() async {
    if (isClosed || !state.canSearch) return;
    final data = state.dataOrDefault;
    final searchGeneration = ++_searchGeneration;
    emit(TripPlannerState.routeSearching(data: data));

    final DataState<RouteResult?> result;
    try {
      result = await search(
        getCheapestRouteUseCase,
        data.departure!,
        data.destination!,
        data.connections,
      );
    } catch (error, stack) {
      if (!isClosed && searchGeneration == _searchGeneration) {
        emit(
          TripPlannerState.routeFailure(
            failure: const UnknownFailure(),
            data: data,
          ),
        );
        FlutterError.reportError(
          FlutterErrorDetails(exception: error, stack: stack),
        );
      }
      return;
    }
    if (isClosed || searchGeneration != _searchGeneration) return;

    switch (result) {
      case DataSuccess(data: final route?):
        emit(TripPlannerState.routeFound(data: data, route: route));
      case DataSuccess(data: null):
        emit(TripPlannerState.noRouteFound(data: data));
      case DataFailed(:final failure):
        emit(TripPlannerState.routeFailure(failure: failure, data: data));
    }
  }
}
