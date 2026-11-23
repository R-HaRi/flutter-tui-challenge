import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../config/environment/app_config.dart';
import '../../../../config/themes/style_guide.dart';
import '../../../../shared_widgets/tp_button.dart';
import '../../../../shared_widgets/tp_card.dart';
import '../../domain/entities/city.dart';
import '../cubit/trip_planner_cubit.dart';
import '../cubit/trip_planner_state.dart';

class DestinationCarousel extends StatefulWidget {
  const DestinationCarousel({super.key, required this.state});

  final TripPlannerState state;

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
    if (widget.state.dataOrDefault.destination != null) {
      _scheduleReveal();
    }
  }

  @override
  void didUpdateWidget(covariant DestinationCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldData = oldWidget.state.dataOrDefault;
    final data = widget.state.dataOrDefault;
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
    final cityCount = widget.state.dataOrDefault.cities.length;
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
      final data = widget.state.dataOrDefault;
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
    final data = widget.state.dataOrDefault;
    return TpCard(
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Explore Destinations',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TpButton(
                label: 'See all',
                variant: TpButtonVariant.text,
                onPressed: data.cities.length > 1 ? _scrollToEnd : null,
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  foregroundColor: StyleGuide.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (data.cities.isEmpty)
            const SizedBox(
              height: 110,
              child: Center(child: Text('No destinations available')),
            )
          else ...[
            LayoutBuilder(
              builder: (context, constraints) {
                final cardWidth = _cardWidth(constraints.maxWidth);
                return SizedBox(
                  height: 160,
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
                  ? StyleGuide.primaryColor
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
    return Semantics(
      label: 'Destination ${city.name}${selected ? ', selected' : ''}',
      button: true,
      selected: selected,
      container: true,
      child: Material(
        color: StyleGuide.surfaceColor,
        borderRadius: StyleGuide.carouselRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: StyleGuide.carouselRadius,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: StyleGuide.carouselRadius,
              border: Border.all(
                color: selected
                    ? StyleGuide.primaryColor
                    : StyleGuide.borderColor,
                width: selected ? 2 : 1,
              ),
            ),
            child: ExcludeSemantics(
              child: ClipRRect(
                borderRadius: StyleGuide.carouselRadius,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _CityImage(city: city),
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
                      const Positioned(
                        top: 5,
                        right: 5,
                        child: CircleAvatar(
                          radius: 11,
                          backgroundColor: StyleGuide.primaryColor,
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
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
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
    );
  }
}

class _CityImage extends StatelessWidget {
  const _CityImage({required this.city});

  final City city;

  @override
  Widget build(BuildContext context) {
    final url = _resolveImageUrl(city.imageUrl);
    if (url == null) return _placeholder();
    return SvgPicture.network(
      url,
      fit: BoxFit.cover,
      placeholderBuilder: (_) => _placeholder(),
      errorBuilder: (_, _, _) => _placeholder(),
    );
  }

  String? _resolveImageUrl(String path) {
    if (path.trim().isEmpty) return null;
    try {
      return Uri.parse(AppConfig.apiBaseUrl).resolve(path).toString();
    } on FormatException {
      return null;
    }
  }

  Widget _placeholder() {
    return const ColoredBox(
      color: StyleGuide.primaryContainerColor,
      child: Center(
        child: Icon(
          Icons.location_city_rounded,
          size: 42,
          color: StyleGuide.primaryColor,
        ),
      ),
    );
  }
}
