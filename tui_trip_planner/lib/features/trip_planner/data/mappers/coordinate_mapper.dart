import 'package:tui_trip_planner/features/trip_planner/data/models/coordinate_dto.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city_coordinate.dart';

extension CoordinateDtoMapper on CoordinateDto {
  CityCoordinate toEntity() {
    final latitude = lat;
    final longitude = long;
    if (latitude == null || longitude == null) {
      throw const FormatException('Missing geographic coordinate.');
    }
    final coordinate = CityCoordinate(latitude: latitude, longitude: longitude);
    if (!coordinate.isValid) {
      throw const FormatException('Invalid geographic coordinate.');
    }
    return coordinate;
  }
}
