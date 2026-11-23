import 'dart:math' as math;

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../config/themes/style_guide.dart';
import '../../domain/entities/route_result.dart';

class RouteMap extends StatelessWidget {
  const RouteMap({
    super.key,
    required this.route,
    this.viewportInsets = EdgeInsets.zero,
    this.controller,
    this.onMapReady,
  });

  final RouteResult route;

  /// Space occupied by overlays when fitting the route on first display.
  final EdgeInsets viewportInsets;

  final MapController? controller;
  final VoidCallback? onMapReady;

  static const _stopHeight = 44.0;
  static const _pinSize = 30.0;
  static const _flightSize = 32.0;
  static const _edgeGap = 8.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => _buildMap(constraints.maxWidth),
  );

  Widget _buildMap(double width) {
    final (:legs, :points, :stops, :flightMidpoints) = _buildRouteGeometry(
      route,
    );

    if (points.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.map_outlined,
              color: StyleGuide.iconMutedColor,
              size: 32,
            ),
            SizedBox(height: 8),
            Text('Route coordinates are unavailable.'),
          ],
        ),
      );
    }

    final availableWidth = width - viewportInsets.horizontal;
    final stopWidth = (availableWidth * 0.34).clamp(60.0, 140.0);
    final stopAlignment = Marker.computePixelAlignment(
      width: stopWidth,
      height: _stopHeight,
      left: _pinSize / 2,
      top: _stopHeight / 2,
    );
    final markerInsets = EdgeInsets.fromLTRB(
      _flightSize / 2 + _edgeGap,
      _stopHeight / 2 + _edgeGap,
      stopWidth - _pinSize / 2 + _edgeGap,
      _stopHeight / 2 + _edgeGap,
    );

    final markers = <Marker>[
      for (var index = 0; index < stops.length; index++)
        Marker(
          point: stops[index].point,
          width: stopWidth,
          height: _stopHeight,
          alignment: stopAlignment,
          child: Semantics(
            label: index == 0
                ? 'Origin: ${stops[index].name}'
                : index == stops.length - 1
                ? 'Destination: ${stops[index].name}'
                : 'Intermediate stop: ${stops[index].name}',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.location_on_rounded,
                  color: StyleGuide.errorColor,
                  size: _pinSize,
                  shadows: const [Shadow(color: Colors.white, blurRadius: 4)],
                ),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x26000000),
                          blurRadius: 5,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      stops[index].name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: StyleGuide.textColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      for (var index = 0; index < flightMidpoints.length; index++)
        Marker(
          point: flightMidpoints[index],
          width: _flightSize,
          height: _flightSize,
          child: Semantics(
            label: 'Flight ${index + 1}',
            child: Container(
              decoration: const BoxDecoration(
                color: StyleGuide.primaryColor,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.flight_rounded,
                size: 17,
                color: Colors.white,
              ),
            ),
          ),
        ),
    ];

    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        onMapReady: onMapReady,
        initialCenter: points.first,
        initialZoom: 3,
        initialCameraFit: _RouteCameraFit(
          coordinates: points,
          padding: viewportInsets + markerInsets,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.tui_trip_planner',
        ),
        PolylineLayer(
          // FlutterMap's culling bounds only accept longitudes within ±180°.
          cullingMargin: points.any((point) => point.longitude.abs() > 180)
              ? null
              : 10,
          polylines: [
            for (final points in legs)
              Polyline(
                points: points,
                strokeWidth: 4,
                color: StyleGuide.primaryColor,
              ),
          ],
        ),
        MarkerLayer(markers: markers),
      ],
    );
  }
}

class _RouteCameraFit extends CameraFit {
  const _RouteCameraFit({required this.coordinates, required this.padding});

  final List<LatLng> coordinates;
  final EdgeInsets padding;

  @override
  MapCamera fit(MapCamera camera) {
    var west = coordinates.first.longitude;
    var east = west;
    for (final point in coordinates) {
      west = math.min(west, point.longitude);
      east = math.max(east, point.longitude);
    }
    final referenceLongitude = (west + east) / 2;

    // Fit around Greenwich so Web Mercator cannot clamp the padded center at
    // the date line. Restore the route's longitude after fitting.
    final fitted = CameraFit.coordinates(
      coordinates: [
        for (final point in coordinates)
          LatLng(point.latitude, point.longitude - referenceLongitude),
      ],
      padding: padding,
      maxZoom: 10,
    ).fit(camera);
    final longitude = fitted.center.longitude + referenceLongitude;
    return fitted.withPosition(
      center: LatLng(fitted.center.latitude, (longitude + 180) % 360 - 180),
    );
  }
}

({
  List<List<LatLng>> legs,
  List<LatLng> points,
  List<({String name, LatLng point})> stops,
  List<LatLng> flightMidpoints,
})
_buildRouteGeometry(RouteResult route) {
  final legs = <List<LatLng>>[];
  final points = <LatLng>[];
  final stops = <({String name, LatLng point})>[];
  final flightMidpoints = <LatLng>[];
  var referenceLongitude = 0.0;
  var hasReferenceLongitude = false;

  for (final leg in route.legs) {
    final from = leg.fromCoordinate;
    final to = leg.toCoordinate;
    if (!from.isValid || !to.isValid) continue;

    final fromLongitude = hasReferenceLongitude
        ? _unwrapLongitude(from.longitude, referenceLongitude)
        : from.longitude;
    final toLongitude = _unwrapLongitude(to.longitude, fromLongitude);
    final fromPoint = LatLng(from.latitude, fromLongitude);
    final toPoint = LatLng(to.latitude, toLongitude);
    if (stops.isEmpty || stops.last.name != leg.from) {
      stops.add((name: leg.from, point: fromPoint));
    }
    stops.add((name: leg.to, point: toPoint));
    legs.add([fromPoint, toPoint]);
    points
      ..add(fromPoint)
      ..add(toPoint);
    flightMidpoints.add(
      LatLng(
        (from.latitude + to.latitude) / 2,
        (fromLongitude + toLongitude) / 2,
      ),
    );
    referenceLongitude = toLongitude;
    hasReferenceLongitude = true;
  }
  return (
    legs: legs,
    points: points,
    stops: stops,
    flightMidpoints: flightMidpoints,
  );
}

double _unwrapLongitude(double longitude, double reference) {
  var result = longitude;
  while (result - reference > 180) {
    result -= 360;
  }
  while (result - reference < -180) {
    result += 360;
  }
  return result;
}
