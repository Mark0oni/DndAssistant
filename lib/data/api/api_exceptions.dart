/// Базовая ошибка API.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic details;

  const ApiException(this.message, {this.statusCode, this.details});

  @override
  String toString() => message;
}

/// Ошибка сети.
class NetworkException extends ApiException {
  const NetworkException(super.message, {super.statusCode, super.details});
}

/// Ошибка валидации.
class ValidationException extends ApiException {
  const ValidationException(super.message, {super.statusCode, super.details});
}

/// Ошибка авторизации.
class UnauthorizedException extends ApiException {
  const UnauthorizedException(super.message, {super.statusCode, super.details});
}

/// Ошибка доступа.
class ForbiddenException extends ApiException {
  const ForbiddenException(super.message, {super.statusCode, super.details});
}

/// Ошибка не найден.
class NotFoundException extends ApiException {
  const NotFoundException(super.message, {super.statusCode, super.details});
}

/// Ошибка сервера.
class ServerException extends ApiException {
  const ServerException(super.message, {super.statusCode, super.details});
}
