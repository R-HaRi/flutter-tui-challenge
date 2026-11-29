import 'package:freezed_annotation/freezed_annotation.dart';

part 'city_coordinate.freezed.dart';

@Freezed(copyWith: false)
class CityCoordinate with _$CityCoordinate {
  const CityCoordinate({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  bool get isValid =>
      latitude.isFinite &&
      longitude.isFinite &&
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180;
}
