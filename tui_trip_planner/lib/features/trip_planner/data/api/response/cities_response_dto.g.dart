// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cities_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CitiesResponseDto _$CitiesResponseDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CitiesResponseDto', json, ($checkedConvert) {
      final val = CitiesResponseDto(
        cities: $checkedConvert(
          'cities',
          (v) => (v as List<dynamic>?)
              ?.map((e) => CityDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CitiesResponseDtoToJson(CitiesResponseDto instance) =>
    <String, dynamic>{'cities': instance.cities};
