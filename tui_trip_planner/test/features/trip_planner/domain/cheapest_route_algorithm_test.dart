import 'package:flutter_test/flutter_test.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/algorithms/cheapest_route_algorithm.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city_coordinate.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/flight_connection.dart';

void main() {
  const algorithm = CheapestRouteAlgorithm();

  FlightConnection connection(String from, String to, int price) =>
      FlightConnection(
        from: from,
        to: to,
        price: price,
        fromCoordinate: const CityCoordinate(latitude: 0, longitude: 0),
        toCoordinate: const CityCoordinate(latitude: 1, longitude: 1),
      );

  test(
    'returns the cheapest direct route when the graph has parallel flights',
    () {
      final cheaper = connection('A', 'B', 20);
      final route = algorithm.findRoute(
        [connection('A', 'B', 30), cheaper, cheaper],
        'A',
        'B',
      );

      expect(route?.totalPrice, 20);
      expect(route?.legs, [cheaper]);
      expect(() => route!.legs.add(cheaper), throwsUnsupportedError);
    },
  );

  test('finds the cheapest total even when another first leg costs less', () {
    final connections = [
      connection('London', 'Rome', 90),
      connection('London', 'Madrid', 1),
      connection('Madrid', 'Rome', 100),
      connection('London', 'Paris', 15),
      connection('Paris', 'Berlin', 15),
      connection('Berlin', 'Rome', 20),
    ];

    final route = algorithm.findRoute(connections, 'London', 'Rome');

    expect(route?.totalPrice, 50);
    expect(route?.legs.map((leg) => leg.to), ['Paris', 'Berlin', 'Rome']);
  });

  test('breaks equal-price city ties alphabetically after discovery', () {
    final connections = [
      connection('Start', 'Beta', 5),
      connection('Start', 'Transfer', 1),
      connection('Transfer', 'Alpha', 4),
      connection('Alpha', 'End', 2),
      connection('Beta', 'End', 2),
    ];

    final route = algorithm.findRoute(connections, 'Start', 'End');

    expect(route?.totalPrice, 7);
    expect(route?.legs.map((leg) => leg.to), ['Transfer', 'Alpha', 'End']);
  });

  test('ignores cheaper flights with an invalid price or coordinates', () {
    final valid = connection('A', 'B', 10);
    const invalidCoordinates = FlightConnection(
      from: 'A',
      to: 'B',
      price: 1,
      fromCoordinate: CityCoordinate(latitude: 0, longitude: 0),
      toCoordinate: CityCoordinate(latitude: 91, longitude: 1),
    );

    final route = algorithm.findRoute(
      [connection('A', 'B', -1), invalidCoordinates, valid],
      'A',
      'B',
    );

    expect(route?.totalPrice, 10);
    expect(route?.legs, [valid]);
  });

  test('returns no route for cities in separate components', () {
    final connections = [connection('A', 'B', 10), connection('C', 'D', 10)];

    expect(algorithm.findRoute(connections, 'A', 'D'), isNull);
  });

  test('honors directed edges', () {
    expect(algorithm.findRoute([connection('A', 'B', 10)], 'B', 'A'), isNull);
  });

  test('finds a zero-cost route through a graph with a zero-cost cycle', () {
    final route = algorithm.findRoute(
      [
        connection('A', 'B', 0),
        connection('B', 'A', 0),
        connection('B', 'C', 0),
        connection('A', 'C', 10),
      ],
      'A',
      'C',
    );

    expect(route?.totalPrice, 0);
    expect(route?.legs.map((leg) => leg.to), ['B', 'C']);
  });

  test('returns no route for identical endpoints', () {
    expect(algorithm.findRoute([connection('A', 'A', 0)], 'A', 'A'), isNull);
  });

  test('does not mutate input connections', () {
    final direct = connection('X', 'Z', 50);
    final firstLeg = connection('X', 'Y', 15);
    final secondLeg = connection('Y', 'Z', 25);
    final connections = [direct, firstLeg, secondLeg];

    algorithm.findRoute(connections, 'X', 'Z');

    expect(connections, [direct, firstLeg, secondLeg]);
  });
}
