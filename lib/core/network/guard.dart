import '../error/exceptions.dart';
import '../error/failures.dart';

/// Turns transport errors into domain [Failure]s, so upper layers never see Dio.
Future<T> guard<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on ApiException catch (e) {
    throw ServerFailure(e.message, reason: e.reason);
  }
}
