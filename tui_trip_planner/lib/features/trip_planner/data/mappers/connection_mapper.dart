import 'package:tui_trip_planner/features/trip_planner/data/mappers/coordinate_mapper.dart';
import 'package:tui_trip_planner/features/trip_planner/data/models/connection_dto.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/flight_connection.dart';

extension ConnectionDtoMapper on ConnectionDto {
  FlightConnection toEntity() {
    final departure = from?.trim();
    final destination = to?.trim();
    final price = this.price;

    if (departure == null || departure.isEmpty) {
      throw const FormatException('Missing departure city.');
    }
    if (destination == null || destination.isEmpty) {
      throw const FormatException('Missing destination city.');
    }
    if (price == null) {
      throw const FormatException('Missing flight price.');
    }
    if (!price.isFinite || price < 0) {
      throw const FormatException('Expected a finite, nonnegative price.');
    }
    final wholePrice = price.toInt();
    if (wholePrice != price) {
      throw const FormatException('Expected a representable integer price.');
    }
    final fromCoordinate = coordinates?.from;
    final toCoordinate = coordinates?.to;
    if (fromCoordinate == null || toCoordinate == null) {
      throw const FormatException('Missing connection coordinates.');
    }

    return FlightConnection(
      from: departure,
      to: destination,
      price: wholePrice,
      fromCoordinate: fromCoordinate.toEntity(),
      toCoordinate: toCoordinate.toEntity(),
    );
  }
}
