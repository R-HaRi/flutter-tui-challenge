import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tui_trip_planner/app/app_error_handler.dart';
import 'package:tui_trip_planner/app/dependency_injection.dart';
import 'package:tui_trip_planner/config/environment/app_config.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/cubit/trip_planner_cubit.dart';

void main() {
  test(
    'registers the API base URL once and creates independent Cubits',
    () async {
      await sl.reset();
      addTearDown(sl.reset);
      configureDependencies();
      expect(sl<Dio>().options.baseUrl, AppConfig.apiBaseUrl);
      final first = sl<TripPlannerCubit>();
      final second = sl<TripPlannerCubit>();
      addTearDown(first.close);
      addTearDown(second.close);
      expect(first, isNot(same(second)));
    },
  );

  test('preserves debug diagnostics and leaves platform errors unhandled', () {
    final previousFlutterHandler = FlutterError.onError;
    final previousPresentation = FlutterError.presentError;
    final dispatcher = PlatformDispatcher.instance;
    final previousPlatformHandler = dispatcher.onError;
    addTearDown(() {
      FlutterError.onError = previousFlutterHandler;
      FlutterError.presentError = previousPresentation;
      dispatcher.onError = previousPlatformHandler;
    });

    final error = StateError('framework');
    final stack = StackTrace.current;
    final details = FlutterErrorDetails(exception: error, stack: stack);
    final presented = <FlutterErrorDetails>[];
    FlutterError.presentError = presented.add;

    AppErrorHandler.configure();
    FlutterError.onError!(details);
    expect(presented, [same(details)]);
    expect(dispatcher.onError!(error, stack), isFalse);
  });
}
