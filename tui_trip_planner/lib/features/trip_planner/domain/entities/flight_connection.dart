import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city_coordinate.dart';

part 'flight_connection.freezed.dart';

@Freezed(copyWith: false)
class FlightConnection with _$FlightConnection {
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
