import 'package:flutter/foundation.dart';

abstract final class AppErrorHandler {
  static void configure() {
    FlutterError.onError = (details) {
      if (kReleaseMode) {
        debugPrint('Flutter error: ${details.exception.runtimeType}');
      } else {
        FlutterError.presentError(details);
      }
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      if (kReleaseMode) debugPrint('Platform error: ${error.runtimeType}');
      // Leave uncaught platform errors to the runtime's default handler.
      return false;
    };
  }
}
