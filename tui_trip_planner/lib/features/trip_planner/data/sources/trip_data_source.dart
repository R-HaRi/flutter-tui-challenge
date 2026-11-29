import 'package:tui_trip_planner/features/trip_planner/domain/entities/city.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/flight_connection.dart';

abstract interface class TripDataSource {
  Future<List<FlightConnection>> getConnections();
  Future<List<City>> getCities();
}
