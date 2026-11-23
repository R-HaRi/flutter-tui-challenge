sealed class Failure {
  const Failure();
}

final class NetworkFailure extends Failure {
  const NetworkFailure();
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure();
}

final class ServerFailure extends Failure {
  const ServerFailure(this.statusCode);

  final int statusCode;
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure(this.statusCode);

  final int statusCode;
}

final class ResponseFailure extends Failure {
  const ResponseFailure(this.statusCode);

  final int? statusCode;
}

final class DataFailure extends Failure {
  const DataFailure();
}

final class CancelledFailure extends Failure {
  const CancelledFailure();
}

final class UnknownFailure extends Failure {
  const UnknownFailure();
}
