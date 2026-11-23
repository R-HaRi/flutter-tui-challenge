import 'package:json_annotation/json_annotation.dart';

import '../../models/connection_dto.dart';

part 'connections_response_dto.g.dart';

@JsonSerializable(checked: true)
class ConnectionsResponseDto {
  const ConnectionsResponseDto({required this.connections});

  factory ConnectionsResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ConnectionsResponseDtoFromJson(json);

  final List<ConnectionDto>? connections;

  Map<String, dynamic> toJson() => _$ConnectionsResponseDtoToJson(this);
}
