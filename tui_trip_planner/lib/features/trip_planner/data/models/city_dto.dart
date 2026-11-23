import 'package:json_annotation/json_annotation.dart';

part 'city_dto.g.dart';

@JsonSerializable()
class CityDto {
  const CityDto({required this.name, required this.imageUrl});

  factory CityDto.fromJson(Map<String, dynamic> json) =>
      _$CityDtoFromJson(json);

  final String? name;
  final String? imageUrl;

  Map<String, dynamic> toJson() => _$CityDtoToJson(this);
}
