import 'package:json_annotation/json_annotation.dart';

import 'package:tui_trip_planner/features/trip_planner/data/api/api_client.dart';
import 'package:tui_trip_planner/features/trip_planner/data/api/response/cities_response_dto.dart';
import 'package:tui_trip_planner/features/trip_planner/data/api/response/connections_response_dto.dart';
import 'package:tui_trip_planner/features/trip_planner/data/mappers/city_mapper.dart';
import 'package:tui_trip_planner/features/trip_planner/data/mappers/connection_mapper.dart';
import 'package:tui_trip_planner/features/trip_planner/data/sources/trip_data_source.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/flight_connection.dart';

class TripSourceRemote implements TripDataSource {
  const TripSourceRemote(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<FlightConnection>> getConnections() async {
    final response = _decode(
      await _apiClient.getConnections(),
      ConnectionsResponseDto.fromJson,
    );
    final connections = response.connections;
    if (connections == null) {
      throw const FormatException('Missing connections list.');
    }
    return connections.map((dto) => dto.toEntity()).toList(growable: false);
  }

  @override
  Future<List<City>> getCities() async {
    final response = _decode(
      await _apiClient.getCities(),
      CitiesResponseDto.fromJson,
    );
    final cities = response.cities;
    if (cities == null) throw const FormatException('Missing cities list.');
    return cities
        .map((dto) => dto.toEntity())
        .whereType<City>()
        .toList(growable: false);
  }

  // Retrofit fetches a JSON map for typed DTOs before calling fromJson.
  // Check the top-level value here so an array cannot fail at that cast.
  static T _decode<T>(
    Object? value,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object.');
    }
    try {
      return fromJson(value);
    } on CheckedFromJsonException catch (error) {
      // The checked DTOs only cast fields and construct data objects.
      if (error.innerError is TypeError) {
        throw const FormatException('Invalid API field type.');
      }
      Error.throwWithStackTrace(
        error.innerError ?? error,
        error.innerStack ?? StackTrace.current,
      );
    }
  }
}
