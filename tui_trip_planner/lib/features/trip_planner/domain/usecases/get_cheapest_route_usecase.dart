import '../../../../core/error/failure.dart';
import '../../../../core/result/data_state.dart';
import '../algorithms/cheapest_route_algorithm.dart';
import '../entities/flight_connection.dart';
import '../entities/route_result.dart';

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
