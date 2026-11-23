// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connection_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConnectionDto _$ConnectionDtoFromJson(Map<String, dynamic> json) =>
    ConnectionDto(
      from: json['from'] as String?,
      to: json['to'] as String?,
      price: json['price'] as num?,
      coordinates: json['coordinates'] == null
          ? null
          : ConnectionCoordinatesDto.fromJson(
              json['coordinates'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$ConnectionDtoToJson(ConnectionDto instance) =>
    <String, dynamic>{
      'from': instance.from,
      'to': instance.to,
      'price': instance.price,
      'coordinates': instance.coordinates,
    };
