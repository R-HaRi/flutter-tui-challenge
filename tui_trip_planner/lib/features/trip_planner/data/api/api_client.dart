import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:tui_trip_planner/config/constants/api_endpoints.dart';

part 'api_client.g.dart';

@RestApi()
abstract class ApiClient {
  factory ApiClient(Dio dio) = _ApiClient;

  @GET(ApiEndpoints.connections)
  @DioResponseType(ResponseType.json)
  Future<dynamic> getConnections();

  @GET(ApiEndpoints.cities)
  @DioResponseType(ResponseType.json)
  Future<dynamic> getCities();
}
