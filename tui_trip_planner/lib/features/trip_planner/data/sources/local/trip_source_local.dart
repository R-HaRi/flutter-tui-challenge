import '../../../domain/entities/city.dart';
import '../../../domain/entities/flight_connection.dart';
import '../trip_data_source.dart';

/// Demonstrates a potential local data source for Trip Planner.
///
/// Local caching is not currently required or implemented.
/// This class is intentionally not registered in dependency injection.
class TripSourceLocal implements TripDataSource {
  const TripSourceLocal();

  @override
  Future<List<FlightConnection>> getConnections() {
    throw UnimplementedError(
      'This method is not implemented for the local data source.',
    );
  }

  @override
  Future<List<City>> getCities() {
    throw UnimplementedError(
      'This method is not implemented for the local data source.',
    );
  }
}
