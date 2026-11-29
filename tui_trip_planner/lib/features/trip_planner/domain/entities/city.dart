import 'package:freezed_annotation/freezed_annotation.dart';

part 'city.freezed.dart';

@Freezed(copyWith: false)
class City with _$City {
  const City({required this.name, required this.imageUrl});

  final String name;
  final String imageUrl;
}
