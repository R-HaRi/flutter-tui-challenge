import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../config/constants/app_assets.dart';
import '../../../../config/themes/style_guide.dart';
import '../../../../shared_widgets/tp_card.dart';
import '../../domain/entities/route_result.dart';
import '../widgets/flight_leg_card.dart';
import '../widgets/route_map.dart';

class FullRouteMapScreen extends StatefulWidget {
  const FullRouteMapScreen({super.key, required this.route});

  final RouteResult route;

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
    final textTheme = Theme.of(context).textTheme;
    final panelMaxHeight = MediaQuery.sizeOf(context).height * 0.52;
    final safeArea = MediaQuery.paddingOf(context);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          RouteMap(
            route: widget.route,
            viewportInsets: EdgeInsets.fromLTRB(
              safeArea.left,
              safeArea.top + _headerClearance,
              safeArea.right + _overlayMargin + _zoomControlWidth,
              safeArea.bottom + _overlayMargin + panelMaxHeight,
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
                      color: Colors.white,
                      shape: const CircleBorder(),
                      elevation: 3,
                      child: IconButton(
                        tooltip: 'Back to trip planner',
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Text('Route Map', style: textTheme.labelSmall),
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
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                elevation: 3,
                child: ValueListenableBuilder<bool>(
                  valueListenable: _mapReady,
                  builder: (context, ready, child) => Column(
                    children: [
                      IconButton(
                        tooltip: 'Zoom in',
                        onPressed: ready ? () => _zoom(1) : null,
                        icon: const Icon(Icons.add_rounded),
                      ),
                      const Divider(height: 1),
                      IconButton(
                        tooltip: 'Zoom out',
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
            bottom: _overlayMargin,
            child: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 480,
                    maxHeight: panelMaxHeight,
                  ),
                  child: TpCard(
                    color: Colors.white,
                    elevation: 4,
                    clipBehavior: Clip.antiAlias,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${widget.route.departure} → '
                                  '${widget.route.destination}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleMedium,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${widget.route.totalPrice}',
                                semanticsLabel:
                                    'Total price ${widget.route.totalPrice}',
                                style: textTheme.titleLarge?.copyWith(
                                  color: StyleGuide.successColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${widget.route.legs.length} '
                            '${widget.route.legs.length == 1 ? 'flight' : 'flights'} · '
                            '${widget.route.legs.isEmpty ? 0 : widget.route.legs.length - 1} stops',
                            style: textTheme.bodySmall?.copyWith(
                              color: StyleGuide.mutedTextColor,
                            ),
                          ),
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
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: StyleGuide.successContainerColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  AppAssets.coins,
                                  width: 23,
                                  height: 23,
                                  excludeFromSemantics: true,
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Text(
                                    'Total Price',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: StyleGuide.successColor,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${widget.route.totalPrice}',
                                  style: textTheme.titleLarge?.copyWith(
                                    color: StyleGuide.successColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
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
