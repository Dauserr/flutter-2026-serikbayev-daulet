import 'api_exception.dart';

String apiErrorMessage(ApiException error) {
  return switch (error) {
    NoConnectionException() => 'No connection',
    NotFoundException() => 'Gone - go back',
    UnauthorizedException() => 'Session expired',
    ServerException(:final status) => 'Server error $status',
    BadResponseException(:final detail) =>
      detail ?? 'Could not read the response',
  };
}
