import 'package:json_annotation/json_annotation.dart';

part 'coordinate_dto.g.dart';

@JsonSerializable()
class CoordinateDto {
  const CoordinateDto({required this.lat, required this.long});

  factory CoordinateDto.fromJson(Map<String, dynamic> json) =>
      _$CoordinateDtoFromJson(json);

  final double? lat;
  final double? long;

  Map<String, dynamic> toJson() => _$CoordinateDtoToJson(this);
}
