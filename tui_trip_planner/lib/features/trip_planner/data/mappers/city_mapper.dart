import 'package:tui_trip_planner/features/trip_planner/data/models/city_dto.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city.dart';

extension CityDtoMapper on CityDto {
  City? toEntity() {
    final cityName = name?.trim();
    if (cityName == null || cityName.isEmpty) return null;

    return City(name: cityName, imageUrl: imageUrl?.trim() ?? '');
  }
}
