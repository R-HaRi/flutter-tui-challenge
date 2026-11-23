import 'package:flutter_test/flutter_test.dart';
import 'package:tui_trip_planner/features/trip_planner/data/api/response/connections_response_dto.dart';
import 'package:tui_trip_planner/features/trip_planner/data/mappers/connection_mapper.dart';
import 'package:tui_trip_planner/features/trip_planner/data/mappers/coordinate_mapper.dart';
import 'package:tui_trip_planner/features/trip_planner/data/models/connection_coordinates_dto.dart';
import 'package:tui_trip_planner/features/trip_planner/data/models/connection_dto.dart';
import 'package:tui_trip_planner/features/trip_planner/data/models/coordinate_dto.dart';

void main() {
  const coordinates = ConnectionCoordinatesDto(
    from: CoordinateDto(lat: -90, long: 180),
    to: CoordinateDto(lat: 90, long: -180),
  );

  ConnectionDto connection({
    String? from = 'London',
    String? to = 'Tokyo',
    num? price = 220,
  }) =>
      ConnectionDto(from: from, to: to, price: price, coordinates: coordinates);

  test(
    'parses a connection with nested coordinates and maps it to the domain',
    () {
      final response = ConnectionsResponseDto.fromJson({
        'connections': [
          {
            'from': ' London ',
            'to': 'Tokyo',
            'price': 220,
            'coordinates': {
              'from': {'lat': 51.5285582, 'long': -0.241681},
              'to': {'lat': 35.652832, 'long': 139.839478},
            },
          },
        ],
      });
      final flight = response.connections!.single.toEntity();

      expect(flight.from, 'London');
      expect(flight.to, 'Tokyo');
      expect(flight.price, 220);
      expect(flight.fromCoordinate.latitude, 51.5285582);
      expect(flight.toCoordinate.longitude, 139.839478);
    },
  );

  test('requires both city names', () {
    expect(() => connection(from: ' ').toEntity(), throwsFormatException);
    expect(() => connection(to: null).toEntity(), throwsFormatException);
  });

  test('requires a finite, nonnegative price representable as an integer', () {
    for (final price in [null, -0.5, 1.25, double.infinity, 1e20]) {
      expect(
        () => connection(price: price).toEntity(),
        throwsFormatException,
        reason: 'price $price',
      );
    }
  });

  test('accepts zero prices and coordinates on the geographic boundary', () {
    final flight = connection(price: 0.0).toEntity();

    expect(flight.price, 0);
    expect(flight.fromCoordinate.latitude, -90);
    expect(flight.toCoordinate.longitude, -180);
  });

  test('requires coordinates for both endpoints', () {
    const incomplete = ConnectionDto(
      from: 'London',
      to: 'Tokyo',
      price: 220,
      coordinates: ConnectionCoordinatesDto(
        from: CoordinateDto(lat: 0, long: 0),
        to: null,
      ),
    );

    expect(incomplete.toEntity, throwsFormatException);
  });

  test('rejects missing, nonfinite, and out-of-range coordinates', () {
    for (final coordinate in const [
      CoordinateDto(lat: null, long: 0),
      CoordinateDto(lat: double.infinity, long: 0),
      CoordinateDto(lat: 91, long: 0),
      CoordinateDto(lat: 0, long: -181),
    ]) {
      expect(
        coordinate.toEntity,
        throwsFormatException,
        reason: 'latitude ${coordinate.lat}, longitude ${coordinate.long}',
      );
    }
  });
}
