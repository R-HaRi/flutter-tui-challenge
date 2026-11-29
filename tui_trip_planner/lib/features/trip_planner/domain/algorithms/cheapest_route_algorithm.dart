import 'package:tui_trip_planner/features/trip_planner/domain/entities/flight_connection.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/route_result.dart';

/// Finds the cheapest flight route using Dijkstra's algorithm.
class CheapestRouteAlgorithm {
  const CheapestRouteAlgorithm();

  /// Returns the cheapest route or null if no valid route exists.
  RouteResult? findRoute(
    List<FlightConnection> connections,
    String departure,
    String destination,
  ) {
    if (connections.isEmpty ||
        departure.trim().isEmpty ||
        destination.trim().isEmpty ||
        departure == destination) {
      return null;
    }

    // Build a directed graph using valid flight connections.
    final graph = <String, List<FlightConnection>>{};
    for (final connection in connections) {
      if (!connection.hasValidPrice || !connection.hasValidCoordinates) {
        continue;
      }
      graph.putIfAbsent(connection.from, () => []).add(connection);
    }

    // Sort connections for deterministic route selection.
    for (final edges in graph.values) {
      edges.sort((a, b) {
        final destination = a.to.compareTo(b.to);
        if (destination != 0) return destination;
        return a.price.compareTo(b.price);
      });
    }
    if (!graph.containsKey(departure)) return null;

    final distances = <String, int>{departure: 0};
    final previous = <String, FlightConnection>{};
    final visited = <String>{};

    while (true) {
      // Select the unvisited city with the lowest total price.
      String? current;
      var currentPrice = 0;
      for (final MapEntry(key: city, value: price) in distances.entries) {
        if (visited.contains(city)) continue;
        if (current == null ||
            price < currentPrice ||
            (price == currentPrice && city.compareTo(current) < 0)) {
          current = city;
          currentPrice = price;
        }
      }
      if (current == null || current == destination) break;
      visited.add(current);

      // Update neighboring cities when a cheaper route is found.
      for (final flight in graph[current] ?? const <FlightConnection>[]) {
        if (visited.contains(flight.to)) continue;
        final int newPrice = currentPrice + flight.price;
        final knownPrice = distances[flight.to];
        if (knownPrice == null || newPrice < knownPrice) {
          distances[flight.to] = newPrice;
          previous[flight.to] = flight;
        }
      }
    }

    final totalPrice = distances[destination];
    if (totalPrice == null) return null;

    // Reconstruct the route from destination to departure.
    final legs = <FlightConnection>[];
    var city = destination;
    while (city != departure) {
      final leg = previous[city];
      if (leg == null) return null;
      legs.add(leg);
      city = leg.from;
    }

    return RouteResult(
      departure: departure,
      destination: destination,
      legs: List<FlightConnection>.unmodifiable(legs.reversed),
      totalPrice: totalPrice,
    );
  }
}
