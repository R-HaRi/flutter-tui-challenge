import 'package:json_annotation/json_annotation.dart';
import 'package:tui_trip_planner/features/trip_planner/data/models/city_dto.dart';

part 'cities_response_dto.g.dart';

@JsonSerializable(checked: true)
class CitiesResponseDto {
  const CitiesResponseDto({required this.cities});

  factory CitiesResponseDto.fromJson(Map<String, dynamic> json) =>
      _$CitiesResponseDtoFromJson(json);

  final List<CityDto>? cities;

  Map<String, dynamic> toJson() => _$CitiesResponseDtoToJson(this);
}
