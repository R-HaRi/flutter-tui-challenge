import 'package:json_annotation/json_annotation.dart';
import 'package:tui_trip_planner/features/trip_planner/data/models/connection_coordinates_dto.dart';

part 'connection_dto.g.dart';

@JsonSerializable()
class ConnectionDto {
  const ConnectionDto({
    required this.from,
    required this.to,
    required this.price,
    required this.coordinates,
  });

  factory ConnectionDto.fromJson(Map<String, dynamic> json) =>
      _$ConnectionDtoFromJson(json);

  final String? from;
  final String? to;
  final num? price;
  final ConnectionCoordinatesDto? coordinates;

  Map<String, dynamic> toJson() => _$ConnectionDtoToJson(this);
}
