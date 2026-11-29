import 'package:json_annotation/json_annotation.dart';
import 'package:tui_trip_planner/features/trip_planner/data/models/coordinate_dto.dart';

part 'connection_coordinates_dto.g.dart';

@JsonSerializable()
class ConnectionCoordinatesDto {
  const ConnectionCoordinatesDto({required this.from, required this.to});

  factory ConnectionCoordinatesDto.fromJson(Map<String, dynamic> json) =>
      _$ConnectionCoordinatesDtoFromJson(json);

  final CoordinateDto? from;
  final CoordinateDto? to;

  Map<String, dynamic> toJson() => _$ConnectionCoordinatesDtoToJson(this);
}
