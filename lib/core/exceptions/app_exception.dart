/// 모든 계층에서 사용할 표준 예외 클래스입니다.
///
/// - 비즈니스/네트워크/인증/검증/서버 오류 등 모든 예외는 AppException(및 하위 클래스)로 throw해야 합니다.
/// - Service/Repository 계층에서 try-catch로 AppException 변환 후 throw.
/// - Provider/UI 계층에서는 AppException만 분기하여 메시지 안내.
///
/// 예시:
/// ```dart
/// try {
///   // ...비즈니스 로직
/// } catch (e, st) {
///   throw AppException('에러 메시지', error: e, stackTrace: st);
/// }
/// ```
class AppException implements Exception {
  final String message;
  final Object? error;
  final StackTrace? stackTrace;
  const AppException(this.message, {this.error, this.stackTrace});

  @override
  String toString() => 'AppException: $message';
}

/// 네트워크 관련 예외
class NetworkException extends AppException {
  const NetworkException(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) : super(message, error: error, stackTrace: stackTrace);
}

/// 인증/인가 관련 예외
class AppAuthException extends AppException {
  const AppAuthException(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) : super(message, error: error, stackTrace: stackTrace);
}

/// 유효성 검사 관련 예외
class ValidationException extends AppException {
  const ValidationException(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) : super(message, error: error, stackTrace: stackTrace);
}

/// 서버 내부 오류 등 기타 예외
class ServerException extends AppException {
  const ServerException(String message, {Object? error, StackTrace? stackTrace})
    : super(message, error: error, stackTrace: stackTrace);
}

/// Request timeout exceptions
class TimeoutException extends AppException {
  const TimeoutException(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) : super(message, error: error, stackTrace: stackTrace);
}

/// Authentication exceptions (401)
class UnauthorizedException extends AppException {
  const UnauthorizedException(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) : super(message, error: error, stackTrace: stackTrace);
}

/// Permission exceptions (403)
class ForbiddenException extends AppException {
  const ForbiddenException(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) : super(message, error: error, stackTrace: stackTrace);
}

/// Resource not found exceptions (404)
class NotFoundException extends AppException {
  const NotFoundException(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) : super(message, error: error, stackTrace: stackTrace);
}

/// Bad request exceptions (400)
class BadRequestException extends AppException {
  const BadRequestException(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) : super(message, error: error, stackTrace: stackTrace);
}

/// Rate limiting exceptions (429)
class RateLimitException extends AppException {
  const RateLimitException(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) : super(message, error: error, stackTrace: stackTrace);
}

/// Request cancellation exceptions
class RequestCancelledException extends AppException {
  const RequestCancelledException(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) : super(message, error: error, stackTrace: stackTrace);
}

/// Unknown or unexpected exceptions
class UnknownException extends AppException {
  const UnknownException(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) : super(message, error: error, stackTrace: stackTrace);
}
