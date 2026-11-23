// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connection_coordinates_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConnectionCoordinatesDto _$ConnectionCoordinatesDtoFromJson(
  Map<String, dynamic> json,
) => ConnectionCoordinatesDto(
  from: json['from'] == null
      ? null
      : CoordinateDto.fromJson(json['from'] as Map<String, dynamic>),
  to: json['to'] == null
      ? null
      : CoordinateDto.fromJson(json['to'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ConnectionCoordinatesDtoToJson(
  ConnectionCoordinatesDto instance,
) => <String, dynamic>{'from': instance.from, 'to': instance.to};
