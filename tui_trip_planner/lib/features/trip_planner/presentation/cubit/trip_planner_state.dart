import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tui_trip_planner/core/error/failure.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/flight_connection.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/route_result.dart';

part 'trip_planner_state.freezed.dart';

@freezed
abstract class TripPlannerData with _$TripPlannerData {
  const factory TripPlannerData({
    @Default(<FlightConnection>[]) List<FlightConnection> connections,
    @Default(<City>[]) List<City> cities,
    @Default(<String>[]) List<String> availableCities,
    String? departure,
    String? destination,
  }) = _TripPlannerData;
}

@freezed
sealed class TripPlannerState with _$TripPlannerState {
  const factory TripPlannerState.initial() = TripPlannerInitial;

  const factory TripPlannerState.loading({
    @Default(TripPlannerData()) TripPlannerData data,
  }) = TripPlannerLoading;

  const factory TripPlannerState.loaded({required TripPlannerData data}) =
      TripPlannerLoaded;

  const factory TripPlannerState.routeSearching({
    required TripPlannerData data,
  }) = TripPlannerRouteSearching;

  const factory TripPlannerState.routeFound({
    required TripPlannerData data,
    required RouteResult route,
  }) = TripPlannerRouteFound;

  const factory TripPlannerState.noRouteFound({required TripPlannerData data}) =
      TripPlannerNoRouteFound;

  const factory TripPlannerState.empty() = TripPlannerEmpty;

  const factory TripPlannerState.failure({
    required Failure failure,
    TripPlannerData? data,
  }) = TripPlannerFailure;

  const factory TripPlannerState.routeFailure({
    required Failure failure,
    required TripPlannerData data,
  }) = TripPlannerRouteFailure;
}

extension TripPlannerStateDataExtension on TripPlannerState {
  bool get canSelect => dataOrDefault.availableCities.isNotEmpty;

  bool get canSwap =>
      this is! TripPlannerFailure &&
      this is! TripPlannerLoading &&
      this is! TripPlannerRouteSearching &&
      _hasValidPair;

  bool get canSearch => canSwap && dataOrDefault.connections.isNotEmpty;

  bool get _hasValidPair {
    final data = dataOrDefault;
    return data.departure != data.destination &&
        data.availableCities.contains(data.departure) &&
        data.availableCities.contains(data.destination);
  }

  TripPlannerData get dataOrDefault => switch (this) {
    TripPlannerLoading(:final data) => data,
    TripPlannerLoaded(:final data) => data,
    TripPlannerRouteSearching(:final data) => data,
    TripPlannerRouteFound(:final data) => data,
    TripPlannerRouteFailure(:final data) => data,
    TripPlannerNoRouteFound(:final data) => data,
    TripPlannerFailure(:final data) => data ?? const TripPlannerData(),
    TripPlannerInitial() => const TripPlannerData(),
    TripPlannerEmpty() => const TripPlannerData(),
  };
}
