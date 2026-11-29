import 'package:flutter_test/flutter_test.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city_coordinate.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/flight_connection.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/route_result.dart';

void main() {
  FlightConnection leg(int price) => FlightConnection(
    from: 'A',
    to: 'B',
    price: price,
    fromCoordinate: CityCoordinate(latitude: 1, longitude: 2),
    toCoordinate: CityCoordinate(latitude: 3, longitude: 4),
  );

  test('entities use nested value equality and stable hashes', () {
    City city(String url) => City(name: 'A', imageUrl: url);
    expect(city('/a.svg'), city('/a.svg'));
    expect(city('/a.svg').hashCode, city('/a.svg').hashCode);
    expect(city('/a.svg'), isNot(city('/b.svg')));
    expect(leg(0).fromCoordinate, leg(1).fromCoordinate);
    expect(leg(0).fromCoordinate, isNot(leg(0).toCoordinate));
    expect(leg(0), leg(0));
    expect(leg(0).hashCode, leg(0).hashCode);
    expect(leg(0), isNot(leg(1)));
  });

  test('route equality is stable after mutation of constructor input', () {
    final input = [leg(0)];
    final first = RouteResult(
      departure: 'A',
      destination: 'B',
      legs: input,
      totalPrice: 0,
    );
    final other = RouteResult(
      departure: 'A',
      destination: 'B',
      legs: [leg(0)],
      totalPrice: 0,
    );
    final originalHash = first.hashCode;
    input.clear();
    expect(() => first.legs.clear(), throwsUnsupportedError);
    expect(first, other);
    expect(first.hashCode, originalHash);
    expect(first.hashCode, other.hashCode);
  });
}
