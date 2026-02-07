import 'package:equatable/equatable.dart';

/// Base class for all failures in the application
abstract class Failure extends Equatable {
  const Failure({
    required this.message,
    required this.code,
    this.data,
  });
  final String message;
  final String code;
  final dynamic data;

  @override
  List<Object?> get props => [message, code, data];
}

/// Server-related failures
class ServerFailure extends Failure {
  const ServerFailure({
    super.message = 'Server error occurred. Please try again.',
    super.code = 'E-SRV',
    super.data,
  });
}

/// Network/connectivity failures
class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'No internet connection. Please check your network.',
    super.code = 'E-NET',
    super.data,
  });
}

/// Offline mode failure
class OfflineFailure extends Failure {
  const OfflineFailure({
    super.message = 'You are offline. Showing cached data.',
    super.code = 'E-OFF',
    super.data,
  });
}

/// Cache/storage failures
class CacheFailure extends Failure {
  const CacheFailure({
    super.message = 'Unable to access local storage.',
    super.code = 'E-CACHE',
    super.data,
  });
}

/// API-related failures
class ApiFailure extends Failure {
  const ApiFailure({
    super.message = 'Service unavailable. Using fallback data.',
    super.code = 'E-API',
    super.data,
  });
}

/// GPS/Location failures
class LocationFailure extends Failure {
  const LocationFailure({
    super.message = 'Location access needed for automatic distance.',
    super.code = 'E-GPS',
    super.data,
  });
}

/// Authentication failures
class AuthFailure extends Failure {
  const AuthFailure({
    super.message = 'Authentication failed. Please sign in again.',
    super.code = 'E-AUTH',
    super.data,
  });
}

/// Validation failures
class ValidationFailure extends Failure {
  const ValidationFailure({
    super.message = 'Invalid input. Please check your data.',
    super.code = 'E-VAL',
    super.data,
  });
}

/// Permission failures
class PermissionFailure extends Failure {
  const PermissionFailure({
    super.message = 'Permission denied. Please grant access in settings.',
    super.code = 'E-PERM',
    super.data,
  });
}

/// AI service failures
class AiFailure extends Failure {
  const AiFailure({
    super.message = 'AI service unavailable. Try again later.',
    super.code = 'E-AI',
    super.data,
  });
}

/// Rate limit failures
class RateLimitFailure extends Failure {
  const RateLimitFailure({
    super.message = 'Daily limit reached. Upgrade to Pro for unlimited access.',
    super.code = 'E-LIMIT',
    super.data,
  });
}

/// Not found failures
class NotFoundFailure extends Failure {
  const NotFoundFailure({
    super.message = 'Requested resource not found.',
    super.code = 'E-404',
    super.data,
  });
}

/// Unknown/unexpected failures
class UnknownFailure extends Failure {
  const UnknownFailure({
    super.message = 'An unexpected error occurred.',
    super.code = 'E-UNK',
    super.data,
  });
}
