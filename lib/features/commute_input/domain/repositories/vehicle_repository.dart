import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/vehicle.dart';

/// Repository interface for vehicles
abstract class VehicleRepository {
  /// Get all saved vehicles
  Future<Either<Failure, List<Vehicle>>> getVehicles();

  /// Get a single vehicle by ID
  Future<Either<Failure, Vehicle>> getVehicleById(String id);

  /// Get vehicles by transport mode
  Future<Either<Failure, List<Vehicle>>> getVehiclesByMode(TransportMode mode);

  /// Save a new vehicle
  Future<Either<Failure, Vehicle>> saveVehicle(Vehicle vehicle);

  /// Update an existing vehicle
  Future<Either<Failure, Vehicle>> updateVehicle(Vehicle vehicle);

  /// Delete a vehicle
  Future<Either<Failure, void>> deleteVehicle(String id);

  /// Set default vehicle
  Future<Either<Failure, void>> setDefaultVehicle(String id);

  /// Get default vehicle
  Future<Either<Failure, Vehicle?>> getDefaultVehicle();
}
