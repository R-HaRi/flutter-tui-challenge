import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../../config/constants/api_endpoints.dart';
import '../../../features/trip_planner/data/api/response/cities_response_dto.dart';
import '../../../features/trip_planner/data/api/response/connections_response_dto.dart';

part 'api_client.g.dart';

@RestApi()
abstract class ApiClient {
  factory ApiClient(Dio dio, {String baseUrl}) = _ApiClient;

  @GET(ApiEndpoints.connections)
  Future<ConnectionsResponseDto?> getConnections();

  @GET(ApiEndpoints.cities)
  Future<CitiesResponseDto?> getCities();
}
