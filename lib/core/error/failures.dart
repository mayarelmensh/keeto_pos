sealed class Failure {
  const Failure(this.message);

  final String message;

  @override
  String toString() => message;
}

class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.reason});

  final String? reason;
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message);
}
