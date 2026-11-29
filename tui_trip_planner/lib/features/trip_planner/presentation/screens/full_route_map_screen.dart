import 'dart:math' as math;

import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/route_result.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/flight_leg_card.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/route_map.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/route_summary_details.dart';
import 'package:tui_trip_planner/l10n/app_localizations.dart';
import 'package:tui_trip_planner/shared_widgets/tp_card.dart';

class FullRouteMapScreen extends StatefulWidget {
  const FullRouteMapScreen({
    super.key,
    required this.route,
    this.showMapTiles = true,
  });

  final RouteResult route;
  final bool showMapTiles;

  @override
  State<FullRouteMapScreen> createState() => _FullRouteMapScreenState();
}

class _FullRouteMapScreenState extends State<FullRouteMapScreen> {
  static const _overlayMargin = 12.0;
  static const _headerClearance = 72.0;
  static const _zoomControlWidth = 48.0;

  final MapController _mapController = MapController();
  final ValueNotifier<bool> _mapReady = ValueNotifier(false);

  @override
  void dispose() {
    _mapReady.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _zoom(double amount) {
    if (!_mapReady.value) return;
    final camera = _mapController.camera;
    _mapController.move(
      camera.center,
      (camera.zoom + amount).clamp(0.0, 15.0).toDouble(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final cameraAttributionSpace = widget.showMapTiles
        ? MediaQuery.textScalerOf(context)
              .scale(38)
              .clamp(48.0, double.infinity)
              .toDouble()
        : 0.0;
    final attributionSpace = widget.showMapTiles
        ? math.max(
            cameraAttributionSpace,
            RouteMap.expandedAttributionHeight(context),
          )
        : 0.0;
    final panelMaxHeight = MediaQuery.sizeOf(context).height * 0.52;
    final safeArea = MediaQuery.paddingOf(context);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          RouteMap(
            route: widget.route,
            showTiles: widget.showMapTiles,
            viewportInsets: EdgeInsets.fromLTRB(
              safeArea.left,
              safeArea.top + _headerClearance,
              safeArea.right + _overlayMargin + _zoomControlWidth,
              safeArea.bottom +
                  _overlayMargin +
                  panelMaxHeight +
                  cameraAttributionSpace,
            ),
            controller: _mapController,
            onMapReady: () {
              if (mounted) _mapReady.value = true;
            },
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(_overlayMargin),
                child: Row(
                  children: [
                    Material(
                      color: colors.surface,
                      shape: const CircleBorder(),
                      elevation: 3,
                      child: IconButton(
                        tooltip: l10n.backToPlanner,
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Material(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(12),
                        elevation: 3,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Text(
                            l10n.routeMap,
                            style: textTheme.labelSmall,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 88,
            right: _overlayMargin,
            child: SafeArea(
              child: Material(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                elevation: 3,
                child: ValueListenableBuilder<bool>(
                  valueListenable: _mapReady,
                  builder: (context, ready, child) => Column(
                    children: [
                      IconButton(
                        tooltip: l10n.zoomIn,
                        onPressed: ready ? () => _zoom(1) : null,
                        icon: const Icon(Icons.add_rounded),
                      ),
                      const Divider(height: 1),
                      IconButton(
                        tooltip: l10n.zoomOut,
                        onPressed: ready ? () => _zoom(-1) : null,
                        icon: const Icon(Icons.remove_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: _overlayMargin,
            right: _overlayMargin,
            bottom: _overlayMargin + attributionSpace,
            child: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 480,
                    maxHeight: panelMaxHeight,
                  ),
                  child: TpCard(
                    color: colors.surface,
                    elevation: 4,
                    clipBehavior: Clip.antiAlias,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RouteHeading(route: widget.route),
                          const SizedBox(height: 8),
                          for (
                            var index = 0;
                            index < widget.route.legs.length;
                            index++
                          )
                            FlightLegCard(
                              index: index + 1,
                              connection: widget.route.legs[index],
                              isLast: index == widget.route.legs.length - 1,
                            ),
                          const SizedBox(height: 8),
                          TotalPriceTile(price: widget.route.totalPrice),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
