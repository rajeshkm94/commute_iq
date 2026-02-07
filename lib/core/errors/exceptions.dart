/// Base exception class for all custom exceptions
class AppException implements Exception {
  const AppException({
    required this.message,
    required this.code,
    this.data,
    this.stackTrace,
  });
  final String message;
  final String code;
  final dynamic data;
  final StackTrace? stackTrace;

  @override
  String toString() => 'AppException[$code]: $message';
}

/// Server exception
class ServerException extends AppException {
  const ServerException({
    super.message = 'Server error occurred',
    super.code = 'E-SRV',
    super.data,
    super.stackTrace,
  });
}

/// Network exception
class NetworkException extends AppException {
  const NetworkException({
    super.message = 'Network error occurred',
    super.code = 'E-NET',
    super.data,
    super.stackTrace,
  });
}

/// Cache exception
class CacheException extends AppException {
  const CacheException({
    super.message = 'Cache error occurred',
    super.code = 'E-CACHE',
    super.data,
    super.stackTrace,
  });
}

/// API exception
class ApiException extends AppException {
  const ApiException({
    super.message = 'API error occurred',
    super.code = 'E-API',
    this.statusCode,
    super.data,
    super.stackTrace,
  });
  final int? statusCode;
}

/// Authentication exception
class AuthException extends AppException {
  const AuthException({
    super.message = 'Authentication failed',
    super.code = 'E-AUTH',
    super.data,
    super.stackTrace,
  });
}

/// Validation exception
class ValidationException extends AppException {
  const ValidationException({
    super.message = 'Validation failed',
    super.code = 'E-VAL',
    this.errors,
    super.data,
    super.stackTrace,
  });
  final Map<String, String>? errors;
}

/// Location exception
class LocationException extends AppException {
  const LocationException({
    super.message = 'Location error occurred',
    super.code = 'E-GPS',
    super.data,
    super.stackTrace,
  });
}

/// AI service exception
class AiException extends AppException {
  const AiException({
    super.message = 'AI service error occurred',
    super.code = 'E-AI',
    super.data,
    super.stackTrace,
  });
}

/// Rate limit exception
class RateLimitException extends AppException {
  const RateLimitException({
    super.message = 'Rate limit exceeded',
    super.code = 'E-LIMIT',
    this.remainingTime,
    super.data,
    super.stackTrace,
  });
  final int? remainingTime;
}

/// Permission exception
class PermissionException extends AppException {
  const PermissionException({
    super.message = 'Permission denied',
    super.code = 'E-PERM',
    this.permissionType,
    super.data,
    super.stackTrace,
  });
  final String? permissionType;
}

/// Not found exception
class NotFoundException extends AppException {
  const NotFoundException({
    super.message = 'Resource not found',
    super.code = 'E-404',
    super.data,
    super.stackTrace,
  });
}
