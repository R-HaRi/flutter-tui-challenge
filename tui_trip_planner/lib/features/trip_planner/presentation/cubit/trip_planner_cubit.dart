import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result/data_state.dart';
import '../../domain/entities/city.dart';
import '../../domain/entities/flight_connection.dart';
import '../../domain/usecases/get_cheapest_route_usecase.dart';
import '../../domain/usecases/get_cities_usecase.dart';
import '../../domain/usecases/get_connections_usecase.dart';
import 'trip_planner_state.dart';

class TripPlannerCubit extends Cubit<TripPlannerState> {
  TripPlannerCubit({
    required this.getConnectionsUseCase,
    required this.getCitiesUseCase,
    required this.getCheapestRouteUseCase,
  }) : super(const TripPlannerState.initial());

  final GetConnectionsUseCase getConnectionsUseCase;
  final GetCitiesUseCase getCitiesUseCase;
  final GetCheapestRouteUseCase getCheapestRouteUseCase;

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
      connections: connections,
      cities: mergedCities,
      availableCities: sortedNames,
      departure: departure,
      destination: destination,
    );
    emit(TripPlannerState.loaded(data: data));
  }

  /// A second tap on an old retry button cannot start another load.
  Future<void> retryLoad() async {
    if (state is TripPlannerFailure ||
        state is TripPlannerRouteFailure ||
        state is TripPlannerEmpty) {
      await loadData();
    }
  }

  /// Clears a previous result whenever the departure changes.
  void selectDeparture(String city) {
    final data = state.dataOrDefault;
    if (!data.availableCities.contains(city) ||
        data.departure == city ||
        state is TripPlannerInitial ||
        state is TripPlannerEmpty ||
        (state is TripPlannerLoading && data.availableCities.isEmpty)) {
      return;
    }
    ++_searchGeneration;
    emit(TripPlannerState.loaded(data: data.copyWith(departure: city)));
  }

  /// Clears a previous result whenever the destination changes.
  void selectDestination(String city) {
    final data = state.dataOrDefault;
    if (!data.availableCities.contains(city) ||
        data.destination == city ||
        state is TripPlannerInitial ||
        state is TripPlannerEmpty ||
        (state is TripPlannerLoading && data.availableCities.isEmpty)) {
      return;
    }
    ++_searchGeneration;
    emit(TripPlannerState.loaded(data: data.copyWith(destination: city)));
  }

  /// Swaps a valid departure and destination and clears any route result.
  void swapCities() {
    if (state is TripPlannerInitial ||
        state is TripPlannerLoading ||
        state is TripPlannerRouteSearching ||
        state is TripPlannerEmpty) {
      return;
    }

    final data = state.dataOrDefault;
    final departure = data.departure;
    final destination = data.destination;
    if (departure == null ||
        destination == null ||
        departure == destination ||
        !data.availableCities.contains(departure) ||
        !data.availableCities.contains(destination)) {
      return;
    }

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

  /// Finds the cheapest route using the domain use case.
  Future<void> findCheapestRoute() async {
    if (state is TripPlannerInitial ||
        state is TripPlannerLoading ||
        state is TripPlannerRouteSearching ||
        state is TripPlannerEmpty ||
        state is TripPlannerFailure ||
        state is TripPlannerRouteFailure) {
      return;
    }
    final data = state.dataOrDefault;
    final departure = data.departure;
    final destination = data.destination;
    if (departure == null ||
        destination == null ||
        departure == destination ||
        data.availableCities.isEmpty) {
      return;
    }

    final searchGeneration = ++_searchGeneration;
    emit(TripPlannerState.routeSearching(data: data));

    if (isClosed || searchGeneration != _searchGeneration) return;
    final result = getCheapestRouteUseCase(
      departure: departure,
      destination: destination,
      connections: data.connections,
    );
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
