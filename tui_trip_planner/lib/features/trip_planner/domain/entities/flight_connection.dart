import 'city_coordinate.dart';

class FlightConnection {
  const FlightConnection({
    required this.from,
    required this.to,
    required this.price,
    required this.fromCoordinate,
    required this.toCoordinate,
  });

  final String from;
  final String to;
  final int price;
  final CityCoordinate fromCoordinate;
  final CityCoordinate toCoordinate;

  bool get hasValidPrice => price >= 0;
  bool get hasValidCities => from.trim().isNotEmpty && to.trim().isNotEmpty;
  bool get hasValidCoordinates =>
      fromCoordinate.isValid && toCoordinate.isValid;
}
