import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/config/themes/style_guide.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/cubit/trip_planner_cubit.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/cubit/trip_planner_state.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/city_selection_section.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/destination_carousel.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/trip_planner_header.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/trip_planner_states.dart';
import 'package:tui_trip_planner/l10n/app_localizations.dart';

class TripPlannerScreen extends StatelessWidget {
  const TripPlannerScreen({super.key, this.showMapTiles = true});

  final bool showMapTiles;

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = MediaQuery.sizeOf(context).width < 360
        ? 16.0
        : 20.0;

    return SafeArea(
      top: true,
      child: RefreshIndicator(
        onRefresh: context.read<TripPlannerCubit>().loadData,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    12,
                    horizontalPadding,
                    32,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const TripPlannerHeader(),
                      const SizedBox(height: StyleGuide.sectionSpacing),
                      _PlannerContent(showMapTiles: showMapTiles),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlannerContent extends StatelessWidget {
  const _PlannerContent({required this.showMapTiles});

  final bool showMapTiles;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final showPlanner = context.select(
      (TripPlannerCubit cubit) =>
          cubit.state.dataOrDefault.availableCities.isNotEmpty &&
          cubit.state is! TripPlannerNoRouteFound,
    );
    if (!showPlanner) return _PlannerStatusContent(showMapTiles: showMapTiles);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.planTrip, style: textTheme.titleLarge?.copyWith(height: 1.2)),
        const SizedBox(height: 4),
        Text(
          l10n.discoverRoute,
          style: textTheme.bodyMedium?.copyWith(height: 1.45),
        ),
        const SizedBox(height: StyleGuide.sectionSpacing),
        const _PlannerCarousel(),
        const SizedBox(height: StyleGuide.sectionSpacing),
        const CitySelectionSection(),
        const SizedBox(height: StyleGuide.sectionSpacing),
        _PlannerStatusContent(showMapTiles: showMapTiles),
      ],
    );
  }
}

class _PlannerCarousel extends StatelessWidget {
  const _PlannerCarousel();

  @override
  Widget build(BuildContext context) {
    final (cities, destination) = context.select((TripPlannerCubit cubit) {
      final data = cubit.state.dataOrDefault;
      return (data.cities, data.destination);
    });
    return DestinationCarousel(cities: cities, destination: destination);
  }
}

class _PlannerStatusContent extends StatelessWidget {
  const _PlannerStatusContent({required this.showMapTiles});

  final bool showMapTiles;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TripPlannerCubit, TripPlannerState>(
      buildWhen: (previous, current) =>
          previous.runtimeType != current.runtimeType ||
          previous is TripPlannerRouteFound &&
              current is TripPlannerRouteFound &&
              previous.route != current.route ||
          previous is TripPlannerFailure &&
              current is TripPlannerFailure &&
              previous.failure != current.failure,
      builder: (context, state) =>
          TripPlannerStatusSection(state: state, showMapTiles: showMapTiles),
    );
  }
}
