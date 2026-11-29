import 'package:tui_trip_planner/core/error/failure.dart';
import 'package:tui_trip_planner/core/result/data_state.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/algorithms/cheapest_route_algorithm.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/flight_connection.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/route_result.dart';

/// Finds the cheapest directed route in the domain layer.
class GetCheapestRouteUseCase {
  const GetCheapestRouteUseCase(this._algorithm);

  final CheapestRouteAlgorithm _algorithm;

  DataState<RouteResult?> call({
    required String departure,
    required String destination,
    required List<FlightConnection> connections,
  }) {
    if (departure == destination) return const DataSuccess(null);
    if (connections.any(
      (connection) =>
          !connection.hasValidCities ||
          !connection.hasValidPrice ||
          !connection.hasValidCoordinates,
    )) {
      return const DataFailed(DataFailure());
    }
    return DataSuccess(
      _algorithm.findRoute(connections, departure, destination),
    );
  }
}
