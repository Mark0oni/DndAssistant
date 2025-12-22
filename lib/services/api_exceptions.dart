class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic details;

  const ApiException(this.message, {this.statusCode, this.details});

  @override
  String toString() => message;
}

class NetworkException extends ApiException {
  const NetworkException(super.message, {super.statusCode, super.details});
}

class ValidationException extends ApiException {
  const ValidationException(super.message, {super.statusCode, super.details});
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException(super.message, {super.statusCode, super.details});
}

class ForbiddenException extends ApiException {
  const ForbiddenException(super.message, {super.statusCode, super.details});
}

class NotFoundException extends ApiException {
  const NotFoundException(super.message, {super.statusCode, super.details});
}

class ServerException extends ApiException {
  const ServerException(super.message, {super.statusCode, super.details});
}
