import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/flight_connection.dart';

part 'route_result.freezed.dart';

@Freezed(copyWith: false)
class RouteResult with _$RouteResult {
  RouteResult({
    required this.departure,
    required this.destination,
    required List<FlightConnection> legs,
    required this.totalPrice,
  }) : legs = List<FlightConnection>.unmodifiable(legs);

  final String departure;
  final String destination;
  final List<FlightConnection> legs;
  final int totalPrice;

  int get stopCount => legs.isEmpty ? 0 : legs.length - 1;
}
