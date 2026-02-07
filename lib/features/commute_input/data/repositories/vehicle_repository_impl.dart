import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/repositories/vehicle_repository.dart';
import '../datasources/vehicle_local_datasource.dart';

/// Implementation of VehicleRepository
class VehicleRepositoryImpl implements VehicleRepository {
  VehicleRepositoryImpl(this._localDatasource);
  final VehicleLocalDatasource _localDatasource;

  @override
  Future<Either<Failure, List<Vehicle>>> getVehicles() async {
    try {
      final vehicles = await _localDatasource.getVehicles();
      return Right(vehicles);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Vehicle>> getVehicleById(String id) async {
    try {
      final vehicle = await _localDatasource.getVehicleById(id);
      if (vehicle == null) {
        return const Left(NotFoundFailure(message: 'Vehicle not found'));
      }
      return Right(vehicle);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Vehicle>>> getVehiclesByMode(
      TransportMode mode,) async {
    try {
      final vehicles = await _localDatasource.getVehiclesByMode(mode);
      return Right(vehicles);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Vehicle>> saveVehicle(Vehicle vehicle) async {
    try {
      await _localDatasource.saveVehicle(vehicle);
      return Right(vehicle);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Vehicle>> updateVehicle(Vehicle vehicle) async {
    try {
      final existingVehicle = await _localDatasource.getVehicleById(vehicle.id);
      if (existingVehicle == null) {
        return const Left(NotFoundFailure(message: 'Vehicle not found'));
      }

      final updatedVehicle = vehicle.copyWith(updatedAt: DateTime.now());
      await _localDatasource.saveVehicle(updatedVehicle);
      return Right(updatedVehicle);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteVehicle(String id) async {
    try {
      await _localDatasource.deleteVehicle(id);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> setDefaultVehicle(String id) async {
    try {
      await _localDatasource.setDefaultVehicle(id);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Vehicle?>> getDefaultVehicle() async {
    try {
      final vehicle = await _localDatasource.getDefaultVehicle();
      return Right(vehicle);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}
