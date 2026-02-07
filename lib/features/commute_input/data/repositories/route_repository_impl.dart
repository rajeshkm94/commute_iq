import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/commute_route.dart';
import '../../domain/repositories/route_repository.dart';
import '../datasources/route_local_datasource.dart';

/// Implementation of RouteRepository
class RouteRepositoryImpl implements RouteRepository {
  RouteRepositoryImpl(this._localDatasource);
  final RouteLocalDatasource _localDatasource;

  @override
  Future<Either<Failure, List<CommuteRoute>>> getRoutes() async {
    try {
      final routes = await _localDatasource.getRoutes();
      return Right(routes);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, CommuteRoute>> getRouteById(String id) async {
    try {
      final route = await _localDatasource.getRouteById(id);
      if (route == null) {
        return const Left(NotFoundFailure(message: 'Route not found'));
      }
      return Right(route);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, CommuteRoute>> saveRoute(CommuteRoute route) async {
    try {
      await _localDatasource.saveRoute(route);
      return Right(route);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, CommuteRoute>> updateRoute(CommuteRoute route) async {
    try {
      final existingRoute = await _localDatasource.getRouteById(route.id);
      if (existingRoute == null) {
        return const Left(NotFoundFailure(message: 'Route not found'));
      }

      final updatedRoute = route.copyWith(updatedAt: DateTime.now());
      await _localDatasource.saveRoute(updatedRoute);
      return Right(updatedRoute);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteRoute(String id) async {
    try {
      await _localDatasource.deleteRoute(id);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> setDefaultRoute(String id) async {
    try {
      await _localDatasource.setDefaultRoute(id);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, CommuteRoute?>> getDefaultRoute() async {
    try {
      final route = await _localDatasource.getDefaultRoute();
      return Right(route);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}
