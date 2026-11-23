import '../../../../../core/api/client/api_client.dart';
import '../../../domain/entities/city.dart';
import '../../../domain/entities/flight_connection.dart';
import '../../mappers/city_mapper.dart';
import '../../mappers/connection_mapper.dart';
import '../trip_data_source.dart';

/// Fetches and maps trip data from the Retrofit API.
class TripSourceRemote implements TripDataSource {
  const TripSourceRemote(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<FlightConnection>> getConnections() async {
    final response = await _apiClient.getConnections();
    final connections = response?.connections;
    if (connections == null) {
      throw const FormatException('Missing connections list.');
    }
    return connections.map((dto) => dto.toEntity()).toList(growable: false);
  }

  @override
  Future<List<City>> getCities() async {
    final response = await _apiClient.getCities();
    final cities = response?.cities;
    if (cities == null) {
      throw const FormatException('Missing cities list.');
    }
    return cities
        .map((dto) => dto.toEntity())
        .whereType<City>()
        .toList(growable: false);
  }
}
