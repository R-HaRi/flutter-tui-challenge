// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connections_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConnectionsResponseDto _$ConnectionsResponseDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ConnectionsResponseDto', json, ($checkedConvert) {
  final val = ConnectionsResponseDto(
    connections: $checkedConvert(
      'connections',
      (v) => (v as List<dynamic>?)
          ?.map((e) => ConnectionDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ConnectionsResponseDtoToJson(
  ConnectionsResponseDto instance,
) => <String, dynamic>{'connections': instance.connections};
