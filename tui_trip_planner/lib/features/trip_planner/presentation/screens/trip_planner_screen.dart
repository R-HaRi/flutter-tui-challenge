import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../config/themes/style_guide.dart';
import '../cubit/trip_planner_cubit.dart';
import '../cubit/trip_planner_state.dart';
import '../widgets/city_selection_section.dart';
import '../widgets/destination_carousel.dart';
import '../widgets/trip_planner_header.dart';
import '../widgets/trip_planner_states.dart';

class TripPlannerScreen extends StatelessWidget {
  const TripPlannerScreen({super.key});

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
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TripPlannerHeader(),
                      SizedBox(height: StyleGuide.sectionSpacing),
                      _PlannerContent(),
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
  const _PlannerContent();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return BlocBuilder<TripPlannerCubit, TripPlannerState>(
      builder: (context, state) {
        if (state is! TripPlannerLoaded && state is! TripPlannerRouteFound) {
          return TripPlannerStatusSection(state: state);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Plan your next trip',
              style: textTheme.titleLarge?.copyWith(height: 1.2),
            ),
            const SizedBox(height: 4),
            Text(
              'Discover the most affordable route to your destination.',
              style: textTheme.bodyMedium?.copyWith(
                color: StyleGuide.mutedTextColor,
                height: 1.45,
              ),
            ),
            const SizedBox(height: StyleGuide.sectionSpacing),
            DestinationCarousel(state: state),
            const SizedBox(height: StyleGuide.sectionSpacing),
            CitySelectionSection(state: state),
            if (state is TripPlannerRouteFound) ...[
              const SizedBox(height: StyleGuide.sectionSpacing),
              TripPlannerStatusSection(state: state),
            ],
          ],
        );
      },
    );
  }
}
