import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/config/themes/style_guide.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/cubit/trip_planner_cubit.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/city_image.dart';
import 'package:tui_trip_planner/l10n/app_localizations.dart';
import 'package:tui_trip_planner/shared_widgets/tp_button.dart';
import 'package:tui_trip_planner/shared_widgets/tp_card.dart';

class DestinationCarousel extends StatefulWidget {
  const DestinationCarousel({
    super.key,
    required this.cities,
    required this.destination,
  });

  final List<City> cities;
  final String? destination;

  @override
  State<DestinationCarousel> createState() => _DestinationCarouselState();
}

class _DestinationCarouselState extends State<DestinationCarousel> {
  static const _itemSpacing = 10.0;

  final ScrollController _controller = ScrollController();
  final ValueNotifier<int> _activeIndex = ValueNotifier(0);
  bool _revealScheduled = false;

  double _cardWidth(double viewportWidth) =>
      (viewportWidth * 0.4).clamp(116.0, 128.0).toDouble();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_updateActiveIndex);
    if (widget.destination != null) {
      _scheduleReveal();
    }
  }

  @override
  void didUpdateWidget(covariant DestinationCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldData = oldWidget;
    final data = widget;
    if (oldData.destination != data.destination ||
        !listEquals(oldData.cities, data.cities)) {
      _scheduleReveal();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _activeIndex.dispose();
    super.dispose();
  }

  void _updateActiveIndex() {
    final cityCount = widget.cities.length;
    if (!_controller.hasClients ||
        !_controller.position.hasViewportDimension ||
        cityCount == 0) {
      return;
    }
    final extent =
        _cardWidth(_controller.position.viewportDimension) + _itemSpacing;
    _activeIndex.value = (_controller.offset / extent).round().clamp(
      0,
      cityCount - 1,
    );
  }

  void _scrollToEnd() {
    if (!_controller.hasClients) return;
    _controller.animateTo(
      _controller.position.maxScrollExtent,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  void _scheduleReveal() {
    if (_revealScheduled) return;
    _revealScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _revealScheduled = false;
      if (!mounted || !_controller.hasClients) return;

      _updateActiveIndex();
      final data = widget;
      final index = data.cities.indexWhere(
        (city) => city.name == data.destination,
      );
      if (index < 0) return;

      final position = _controller.position;
      final extent = _cardWidth(position.viewportDimension) + _itemSpacing;
      final target = (index * extent)
          .clamp(0.0, position.maxScrollExtent)
          .toDouble();
      if ((position.pixels - target).abs() < 1) return;
      _controller.animateTo(
        target,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = widget;
    final l10n = AppLocalizations.of(context);
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final title = Text(
      l10n.explore,
      style: Theme.of(context).textTheme.titleMedium,
    );
    final seeAll = TpButton(
      label: l10n.seeAll,
      variant: TpButtonVariant.text,
      onPressed: data.cities.length > 1 ? _scrollToEnd : null,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        foregroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
    return TpCard(
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (textScale > 1.3) ...[
            title,
            seeAll,
          ] else
            Row(
              children: [
                Expanded(child: title),
                seeAll,
              ],
            ),
          const SizedBox(height: 8),
          if (data.cities.isEmpty)
            SizedBox(
              height: 110,
              child: Center(child: Text(l10n.noDestinations)),
            )
          else ...[
            LayoutBuilder(
              builder: (context, constraints) {
                final cardWidth = _cardWidth(constraints.maxWidth);
                return SizedBox(
                  height: 160 + 42 * (textScale - 1).clamp(0, double.infinity),
                  child: ListView.separated(
                    controller: _controller,
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    scrollDirection: Axis.horizontal,
                    itemCount: data.cities.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: _itemSpacing),
                    itemBuilder: (context, index) {
                      final city = data.cities[index];
                      return SizedBox(
                        width: cardWidth,
                        child: _DestinationCard(
                          city: city,
                          selected: data.destination == city.name,
                          onTap: () => context
                              .read<TripPlannerCubit>()
                              .selectDestination(city.name),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            if (data.cities.length > 1) ...[
              const SizedBox(height: 10),
              ValueListenableBuilder<int>(
                valueListenable: _activeIndex,
                builder: (context, activeIndex, child) =>
                    _CarouselPageIndicator(
                      itemCount: data.cities.length,
                      activeIndex: activeIndex,
                    ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _CarouselPageIndicator extends StatelessWidget {
  const _CarouselPageIndicator({
    required this.itemCount,
    required this.activeIndex,
  });

  final int itemCount;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    final indicatorCount = itemCount.clamp(1, 5);
    final activeDot = (activeIndex * indicatorCount / itemCount).floor().clamp(
      0,
      indicatorCount - 1,
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var index = 0; index < indicatorCount; index++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: index == activeDot ? 10 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: index == activeDot
                  ? Theme.of(context).colorScheme.primary
                  : StyleGuide.iconMutedColor.withValues(alpha: 0.45),
              shape: BoxShape.circle,
            ),
          ),
      ],
    );
  }
}

class _DestinationCard extends StatelessWidget {
  const _DestinationCard({
    required this.city,
    required this.selected,
    required this.onTap,
  });

  final City city;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: selected
          ? l10n.selectedDestinationCard(city.name)
          : l10n.destinationCard(city.name),
      button: true,
      selected: selected,
      container: true,
      child: Tooltip(
        message: city.name,
        excludeFromSemantics: true,
        child: Material(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: StyleGuide.carouselRadius,
          child: InkWell(
            onTap: onTap,
            borderRadius: StyleGuide.carouselRadius,
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: StyleGuide.carouselRadius,
                border: Border.all(
                  color: selected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outlineVariant,
                  width: selected ? 2 : 1,
                ),
              ),
              child: ExcludeSemantics(
                child: ClipRRect(
                  borderRadius: StyleGuide.carouselRadius,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CityImage(path: city.imageUrl),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.72),
                            ],
                            stops: const [0.35, 1],
                          ),
                        ),
                      ),
                      if (selected)
                        Positioned(
                          top: 5,
                          right: 5,
                          child: CircleAvatar(
                            radius: 11,
                            backgroundColor: Theme.of(context)
                                .colorScheme
                                .primary,
                            child: Icon(
                              Icons.check_rounded,
                              size: 15,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      Positioned(
                        left: 6,
                        right: 6,
                        bottom: 7,
                        child: Text(
                          city.name,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Colors.white,
                                height: 1.1,
                                shadows: const [
                                  Shadow(color: Colors.black87, blurRadius: 5),
                                ],
                              ),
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
    );
  }
}
