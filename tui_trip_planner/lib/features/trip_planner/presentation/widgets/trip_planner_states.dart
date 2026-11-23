import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../config/themes/style_guide.dart';
import '../../../../core/error/failure.dart';
import '../../../../shared_widgets/tp_button.dart';
import '../../../../shared_widgets/tp_progress_indicator.dart';
import '../cubit/trip_planner_cubit.dart';
import '../cubit/trip_planner_state.dart';
import 'route_summary_card.dart';
import 'state_illustration.dart';

class TripPlannerStatusSection extends StatelessWidget {
  const TripPlannerStatusSection({super.key, required this.state});

  final TripPlannerState state;

  static final _filledActionStyle = FilledButton.styleFrom(
    minimumSize: const Size.fromHeight(46),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  );
  static final _outlinedActionStyle = OutlinedButton.styleFrom(
    foregroundColor: StyleGuide.primaryColor,
    side: const BorderSide(color: StyleGuide.primaryColor),
    minimumSize: const Size.fromHeight(46),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  );

  @override
  Widget build(BuildContext context) {
    switch (state) {
      case TripPlannerInitial():
      case TripPlannerLoading():
        return const _PlannerStatus(
          illustration: StateIllustrationKind.routeLoading,
          illustrationLabel: 'Airplane flying through clouds',
          title: 'Loading destinations…',
          message: 'Finding available flight destinations.',
          progress: true,
        );
      case TripPlannerRouteSearching():
        return const _PlannerStatus(
          illustration: StateIllustrationKind.routeLoading,
          illustrationLabel: 'Airplane flying through clouds',
          title: 'Finding the cheapest route…',
          message: 'This may take a few seconds.',
          progress: true,
        );
      case TripPlannerEmpty():
        return _PlannerStatus(
          illustration: StateIllustrationKind.emptyCities,
          illustrationLabel: 'City skyline with a search icon',
          title: 'No cities available',
          message: 'There are no flight destinations available right now.',
          action: TpButton(
            variant: TpButtonVariant.outlined,
            style: _outlinedActionStyle,
            label: 'Retry',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: context.read<TripPlannerCubit>().retryLoad,
          ),
        );
      case TripPlannerFailure(:final failure) ||
          TripPlannerRouteFailure(:final failure):
        return _PlannerStatus(
          illustration: StateIllustrationKind.networkError,
          illustrationLabel: 'Warning sign in front of clouds',
          title: state is TripPlannerRouteFailure
              ? 'Unable to calculate the route'
              : 'Something went wrong',
          message: _failureMessage(failure),
          action: TpButton(
            style: _filledActionStyle,
            label: 'Retry',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: context.read<TripPlannerCubit>().retryLoad,
          ),
        );
      case TripPlannerNoRouteFound():
        return _PlannerStatus(
          illustration: StateIllustrationKind.noRoute,
          illustrationLabel: 'Direction signpost',
          title: 'No route found',
          message:
              "We couldn't find a flight route between the selected cities.",
          action: TpButton(
            variant: TpButtonVariant.outlined,
            style: _outlinedActionStyle,
            label: 'Try Another Route',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: context.read<TripPlannerCubit>().returnToPlanning,
          ),
        );
      case TripPlannerRouteFound(:final route):
        return RouteSummaryCard(route: route);
      case TripPlannerLoaded():
        return const SizedBox.shrink();
    }
  }
}

String _failureMessage(Failure failure) => switch (failure) {
  NetworkFailure() =>
    'Unable to connect. Please check your internet connection and try again.',
  TimeoutFailure() => 'The request took too long. Please try again.',
  ServerFailure() =>
    'Flight information is temporarily unavailable. Please try again.',
  UnauthorizedFailure() =>
    'Access to flight information was denied. Please try again.',
  ResponseFailure() =>
    'We couldn’t retrieve flight information. Please try again.',
  DataFailure() => 'The flight information is invalid. Please try again.',
  CancelledFailure() => 'The request was cancelled. Please try again.',
  UnknownFailure() => 'Something unexpected happened. Please try again.',
};

class _PlannerStatus extends StatelessWidget {
  const _PlannerStatus({
    required this.illustration,
    required this.illustrationLabel,
    required this.title,
    required this.message,
    this.progress = false,
    this.action,
  });

  final StateIllustrationKind illustration;
  final String illustrationLabel;
  final String title;
  final String message;
  final bool progress;
  final TpButton? action;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 18),
      child: Column(
        children: [
          StateIllustration(
            kind: illustration,
            semanticsLabel: illustrationLabel,
          ),
          const SizedBox(height: 8),
          Text(title, textAlign: TextAlign.center, style: textTheme.titleLarge),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: StyleGuide.mutedTextColor,
                height: 1.4,
              ),
            ),
          ),
          if (progress) ...[
            const SizedBox(height: 18),
            const TpProgressIndicator(size: 36, semanticsLabel: 'Loading'),
          ],
          if (action != null) ...[
            const SizedBox(height: 18),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 144),
              child: action!,
            ),
          ],
        ],
      ),
    );
  }
}
