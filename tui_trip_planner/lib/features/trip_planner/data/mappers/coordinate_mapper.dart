import '../../domain/entities/city_coordinate.dart';
import '../models/coordinate_dto.dart';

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
