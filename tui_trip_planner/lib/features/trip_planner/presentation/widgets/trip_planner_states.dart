import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/core/error/failure.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/cubit/trip_planner_cubit.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/cubit/trip_planner_state.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/route_summary_card.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/state_illustration.dart';
import 'package:tui_trip_planner/l10n/app_localizations.dart';
import 'package:tui_trip_planner/shared_widgets/tp_button.dart';
import 'package:tui_trip_planner/shared_widgets/tp_progress_indicator.dart';

class TripPlannerStatusSection extends StatelessWidget {
  const TripPlannerStatusSection({
    super.key,
    required this.state,
    this.showMapTiles = true,
  });

  final TripPlannerState state;
  final bool showMapTiles;

  static final _filledActionStyle = FilledButton.styleFrom(
    minimumSize: const Size.fromHeight(46),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  );
  static final _outlinedActionStyle = OutlinedButton.styleFrom(
    minimumSize: const Size.fromHeight(46),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<TripPlannerCubit>();
    switch (state) {
      case TripPlannerInitial():
      case TripPlannerLoading():
        return _PlannerStatus(
          illustration: StateIllustrationKind.routeLoading,
          illustrationLabel: l10n.airplane,
          title: l10n.loadingCities,
          message: l10n.findingCities,
          progress: true,
        );
      case TripPlannerRouteSearching():
        return _PlannerStatus(
          illustration: StateIllustrationKind.routeLoading,
          illustrationLabel: l10n.airplane,
          title: l10n.findingCheapest,
          message: l10n.mayTakeSeconds,
          progress: true,
        );
      case TripPlannerEmpty():
        return _PlannerStatus(
          illustration: StateIllustrationKind.emptyCities,
          illustrationLabel: l10n.skyline,
          title: l10n.noCities,
          message: l10n.noCitiesMessage,
          action: TpButton(
            variant: TpButtonVariant.outlined,
            style: _outlinedActionStyle,
            label: l10n.retry,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: context.read<TripPlannerCubit>().retryLoad,
          ),
        );
      case TripPlannerFailure(:final failure) ||
          TripPlannerRouteFailure(:final failure):
        return _PlannerStatus(
          illustration: StateIllustrationKind.networkError,
          illustrationLabel: l10n.warning,
          title: state is TripPlannerRouteFailure
              ? l10n.routeError
              : l10n.unexpectedError,
          message: state is TripPlannerRouteFailure
              ? l10n.routeErrorMessage
              : _failureMessage(l10n, failure),
          action:
              state is! TripPlannerRouteFailure &&
                  failure is UnauthorizedFailure
              ? null
              : TpButton(
                  style: _filledActionStyle,
                  label: state is TripPlannerRouteFailure
                      ? l10n.retrySearch
                      : l10n.retry,
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: state is TripPlannerRouteFailure
                      ? cubit.retrySearch
                      : cubit.retryLoad,
                ),
        );
      case TripPlannerNoRouteFound():
        return _PlannerStatus(
          illustration: StateIllustrationKind.noRoute,
          illustrationLabel: l10n.signpost,
          title: l10n.noRoute,
          message: l10n.noRouteMessage,
          action: TpButton(
            variant: TpButtonVariant.outlined,
            style: _outlinedActionStyle,
            label: l10n.anotherRoute,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: context.read<TripPlannerCubit>().returnToPlanning,
          ),
        );
      case TripPlannerRouteFound(:final route):
        return RouteSummaryCard(route: route, showMapTiles: showMapTiles);
      case TripPlannerLoaded():
        return const SizedBox.shrink();
    }
  }
}

String _failureMessage(AppLocalizations l10n, Failure failure) =>
    switch (failure) {
      NetworkFailure() => l10n.networkError,
      TimeoutFailure() => l10n.timeoutError,
      ServerFailure() => l10n.serverError,
      UnauthorizedFailure() => l10n.unauthorizedError,
      ResponseFailure() => l10n.responseError,
      DataFailure() => l10n.dataError,
      CancelledFailure() => l10n.cancelledError,
      UnknownFailure() => l10n.unknownError,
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
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
          if (progress) ...[
            const SizedBox(height: 18),
            TpProgressIndicator(
              size: 36,
              semanticsLabel: AppLocalizations.of(context).loading,
            ),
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
