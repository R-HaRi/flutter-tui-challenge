import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/city.dart';
import '../../domain/entities/flight_connection.dart';
import '../../domain/entities/route_result.dart';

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
