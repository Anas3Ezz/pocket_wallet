sealed class Failure {
  const Failure();
}

final class NetworkFailure extends Failure {
  const NetworkFailure();
}

final class ServerFailure extends Failure {
  const ServerFailure();
}

final class UnknownFailure extends Failure {
  const UnknownFailure();
}
