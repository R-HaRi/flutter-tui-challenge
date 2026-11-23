import 'package:json_annotation/json_annotation.dart';

import '../../models/city_dto.dart';

part 'cities_response_dto.g.dart';

@JsonSerializable(checked: true)
class CitiesResponseDto {
  const CitiesResponseDto({required this.cities});

  factory CitiesResponseDto.fromJson(Map<String, dynamic> json) =>
      _$CitiesResponseDtoFromJson(json);

  final List<CityDto>? cities;

  Map<String, dynamic> toJson() => _$CitiesResponseDtoToJson(this);
}
