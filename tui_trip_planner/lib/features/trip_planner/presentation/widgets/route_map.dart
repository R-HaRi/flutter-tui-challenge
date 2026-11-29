import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/config/environment/map_tile_config.dart';
import 'package:tui_trip_planner/config/themes/style_guide.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/route_result.dart';
import 'package:tui_trip_planner/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

const _attributionTarget = 48.0;
const _attributionInset = 4.0;
const _creditPadding = 12.0;

class RouteMap extends StatelessWidget {
  const RouteMap({
    super.key,
    required this.route,
    this.viewportInsets = EdgeInsets.zero,
    this.controller,
    this.onMapReady,
    this.showTiles = true,
  });

  final RouteResult route;
  final bool showTiles;

  /// Space occupied by overlays when fitting the route on first display.
  final EdgeInsets viewportInsets;

  final MapController? controller;
  final VoidCallback? onMapReady;

  static const _stopHeight = 44.0;
  static const _pinSize = 30.0;
  static const _flightSize = 32.0;
  static const _edgeGap = 8.0;

  /// Maximum footer height so a fullscreen itinerary can clear the credit.
  static double expandedAttributionHeight(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final width =
        MediaQuery.sizeOf(context).width -
        padding.left -
        math.max(padding.right, _attributionInset) -
        _attributionTarget -
        _creditPadding;
    final credit = TextPainter(
      text: TextSpan(
        text: MapTileConfig.attribution,
        style: Theme.of(context).textTheme.bodySmall,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: math.max(0, width));
    final height = math.max(_attributionTarget, credit.height);
    credit.dispose();
    return height + math.max(0, _attributionInset - padding.bottom);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => _buildMap(context, constraints.maxWidth),
  );

  Widget _buildMap(BuildContext context, double width) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final stopHeight = math.max(
      _stopHeight,
      MediaQuery.textScalerOf(context).scale(15) + 16,
    );
    final (:legs, :points, :stops, :flightMidpoints) = _buildRouteGeometry(
      route,
    );

    if (points.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.map_outlined, color: colors.onSurfaceVariant, size: 32),
            SizedBox(height: 8),
            Text(l10n.coordinatesUnavailable),
          ],
        ),
      );
    }

    final availableWidth = width - viewportInsets.horizontal;
    final stopWidth = (availableWidth * 0.34).clamp(60.0, 140.0);
    final stopAlignment = Marker.computePixelAlignment(
      width: stopWidth,
      height: stopHeight,
      left: _pinSize / 2,
      top: stopHeight / 2,
    );
    final markerInsets = EdgeInsets.fromLTRB(
      _flightSize / 2 + _edgeGap,
      stopHeight / 2 + _edgeGap,
      stopWidth - _pinSize / 2 + _edgeGap,
      stopHeight / 2 + _edgeGap,
    );

    final markers = <Marker>[
      for (var index = 0; index < stops.length; index++)
        Marker(
          point: stops[index].point,
          width: stopWidth,
          height: stopHeight,
          alignment: stopAlignment,
          child: Semantics(
            label: index == 0
                ? l10n.originMarker(stops[index].name)
                : index == stops.length - 1
                ? l10n.destinationMarker(stops[index].name)
                : l10n.stopMarker(stops[index].name),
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
                      color: colors.surface,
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
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(fontWeight: FontWeight.w700),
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
            label: l10n.flightNumber(index + 1),
            child: Container(
              decoration: BoxDecoration(
                color: colors.primary,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.flight_rounded,
                size: 17,
                color: colors.onPrimary,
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
        backgroundColor: colors.surfaceContainerHighest,
        initialCameraFit: _RouteCameraFit(
          coordinates: points,
          padding: viewportInsets + markerInsets,
        ),
      ),
      children: [
        if (showTiles)
          TileLayer(
            urlTemplate: MapTileConfig.url,
            tileProvider: NetworkTileProvider(
              headers: {if (!kIsWeb) 'User-Agent': MapTileConfig.userAgent},
            ),
            maxNativeZoom: MapTileConfig.maxNativeZoom,
          ),
        RouteLineLayer(legs: legs, color: colors.primary),
        MarkerLayer(markers: markers),
        if (showTiles) const _MapAttribution(),
      ],
    );
  }
}

class _MapAttribution extends StatefulWidget {
  const _MapAttribution();

  @override
  State<_MapAttribution> createState() => _MapAttributionState();
}

class _MapAttributionState extends State<_MapAttribution> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(
        right: _attributionInset,
        bottom: _attributionInset,
      ),
      child: Align(
        alignment: Alignment.bottomRight,
        child: Material(
          color: theme.colorScheme.surface.withValues(
            alpha: _expanded ? 0.95 : 0.6,
          ),
          borderRadius: BorderRadius.circular(24),
          child: AnimatedSize(
            alignment: Alignment.bottomRight,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 160),
            curve: Curves.easeInOut,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_expanded)
                  Flexible(
                    child: Semantics(
                      link: true,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.only(left: _creditPadding),
                          minimumSize: const Size.square(_attributionTarget),
                          tapTargetSize: MaterialTapTargetSize.padded,
                          visualDensity: VisualDensity.standard,
                          foregroundColor: theme.colorScheme.onSurface,
                          textStyle: theme.textTheme.bodySmall,
                        ),
                        onPressed: () =>
                            launchUrl(Uri.parse(MapTileConfig.attributionUrl)),
                        child: const Text(
                          MapTileConfig.attribution,
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ),
                  ),
                SizedBox.square(
                  dimension: _attributionTarget,
                  child: Semantics(
                    expanded: _expanded,
                    child: IconButton(
                      tooltip: _expanded
                          ? l10n.hideMapAttribution
                          : l10n.showMapAttribution,
                      onPressed: () => setState(() => _expanded = !_expanded),
                      color: theme.colorScheme.onSurface,
                      icon: const Icon(Icons.info_outline, size: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws the already-unwrapped itinerary using the map's camera coordinates.
class RouteLineLayer extends StatelessWidget {
  const RouteLineLayer({super.key, required this.legs, required this.color});

  final List<List<LatLng>> legs;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    return MobileLayerTransformer(
      child: CustomPaint(
        size: camera.size,
        painter: _RouteLinePainter(camera, legs, color),
      ),
    );
  }
}

class _RouteLinePainter extends CustomPainter {
  const _RouteLinePainter(this.camera, this.legs, this.color);

  static const _strokeWidth = 4.0;

  final MapCamera camera;
  final List<List<LatLng>> legs;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round;
    final worldWidth = camera.getWorldWidthAtZoom();

    for (final leg in legs) {
      final from = camera.getOffsetFromOrigin(leg.first);
      final to = camera.getOffsetFromOrigin(leg.last);
      if (!from.isFinite || !to.isFinite) continue;

      // Compute the visible world copies directly. The package polyline
      // painter's iterative wrap search throws on this route in Flutter web.
      final west = math.min(from.dx, to.dx) - _strokeWidth / 2;
      final east = math.max(from.dx, to.dx) + _strokeWidth / 2;
      final firstCopy = worldWidth == 0 ? 0 : (-east / worldWidth).ceil();
      final lastCopy = worldWidth == 0
          ? 0
          : ((size.width - west) / worldWidth).floor();

      for (var copy = firstCopy; copy <= lastCopy; copy++) {
        final shift = Offset(copy * worldWidth, 0);
        canvas.drawLine(from + shift, to + shift, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_RouteLinePainter oldDelegate) =>
      camera != oldDelegate.camera ||
      legs != oldDelegate.legs ||
      color != oldDelegate.color;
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
