import 'package:tui_trip_planner/core/error/failure.dart';

sealed class DataState<T> {
  const DataState();
}

/// Represents a successful operation.
final class DataSuccess<T> extends DataState<T> {
  const DataSuccess(this.data);

  final T data;
}

/// Represents a failed operation.
final class DataFailed<T> extends DataState<T> {
  const DataFailed(this.failure);

  final Failure failure;
}
