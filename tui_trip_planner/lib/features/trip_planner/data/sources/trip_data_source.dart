import '../../domain/entities/city.dart';
import '../../domain/entities/flight_connection.dart';

abstract interface class TripDataSource {
  Future<List<FlightConnection>> getConnections();
  Future<List<City>> getCities();
}
