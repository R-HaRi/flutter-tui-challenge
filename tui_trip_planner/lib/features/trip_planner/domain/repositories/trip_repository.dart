import '../../../../core/result/data_state.dart';
import '../entities/city.dart';
import '../entities/flight_connection.dart';

abstract interface class TripRepository {
  Future<DataState<List<FlightConnection>>> getConnections();
  Future<DataState<List<City>>> getCities();
}
