import '../../domain/entities/city.dart';
import '../models/city_dto.dart';

extension CityDtoMapper on CityDto {
  City? toEntity() {
    final cityName = name?.trim();
    if (cityName == null || cityName.isEmpty) return null;

    return City(name: cityName, imageUrl: imageUrl?.trim() ?? '');
  }
}
