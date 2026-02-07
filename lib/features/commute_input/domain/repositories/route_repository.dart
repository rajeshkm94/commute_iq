import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/commute_route.dart';

/// Repository interface for commute routes
abstract class RouteRepository {
  /// Get all saved routes
  Future<Either<Failure, List<CommuteRoute>>> getRoutes();

  /// Get a single route by ID
  Future<Either<Failure, CommuteRoute>> getRouteById(String id);

  /// Save a new route
  Future<Either<Failure, CommuteRoute>> saveRoute(CommuteRoute route);

  /// Update an existing route
  Future<Either<Failure, CommuteRoute>> updateRoute(CommuteRoute route);

  /// Delete a route
  Future<Either<Failure, void>> deleteRoute(String id);

  /// Set default route
  Future<Either<Failure, void>> setDefaultRoute(String id);

  /// Get default route
  Future<Either<Failure, CommuteRoute?>> getDefaultRoute();
}
