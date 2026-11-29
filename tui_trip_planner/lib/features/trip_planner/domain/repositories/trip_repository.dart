import 'package:tui_trip_planner/core/result/data_state.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/flight_connection.dart';

abstract interface class TripRepository {
  Future<DataState<List<FlightConnection>>> getConnections();
  Future<DataState<List<City>>> getCities();
}
