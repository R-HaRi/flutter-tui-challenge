import 'flight_connection.dart';

class RouteResult {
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
}
