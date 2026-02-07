import 'dart:convert';
import 'package:hive/hive.dart';
import '../../domain/entities/vehicle.dart';

/// Local data source for vehicles using Hive
class VehicleLocalDatasource {
  VehicleLocalDatasource(this._box);
  final Box<dynamic> _box;

  /// Get all vehicles
  Future<List<Vehicle>> getVehicles() async {
    final vehicles = <Vehicle>[];

    for (final key in _box.keys) {
      final data = _box.get(key);
      if (data != null) {
        vehicles.add(
            _mapToVehicle(jsonDecode(data as String) as Map<String, dynamic>,),);
      }
    }

    // Sort by creation date
    vehicles.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return vehicles;
  }

  /// Get vehicle by ID
  Future<Vehicle?> getVehicleById(String id) async {
    final data = _box.get(id);
    if (data == null) return null;
    return _mapToVehicle(jsonDecode(data as String) as Map<String, dynamic>);
  }

  /// Get vehicles by mode
  Future<List<Vehicle>> getVehiclesByMode(TransportMode mode) async {
    final allVehicles = await getVehicles();
    return allVehicles.where((v) => v.mode == mode).toList();
  }

  /// Save vehicle
  Future<void> saveVehicle(Vehicle vehicle) async {
    await _box.put(vehicle.id, jsonEncode(_mapFromVehicle(vehicle)));
  }

  /// Delete vehicle
  Future<void> deleteVehicle(String id) async {
    await _box.delete(id);
  }

  /// Set default vehicle
  Future<void> setDefaultVehicle(String id) async {
    // First, unset all defaults
    for (final key in _box.keys) {
      final data = _box.get(key);
      if (data != null) {
        final vehicle =
            _mapToVehicle(jsonDecode(data as String) as Map<String, dynamic>);
        if (vehicle.isDefault) {
          await saveVehicle(
              vehicle.copyWith(isDefault: false, updatedAt: DateTime.now(),),);
        }
      }
    }

    // Set new default
    final vehicle = await getVehicleById(id);
    if (vehicle != null) {
      await saveVehicle(
          vehicle.copyWith(isDefault: true, updatedAt: DateTime.now(),),);
    }
  }

  /// Get default vehicle
  Future<Vehicle?> getDefaultVehicle() async {
    for (final key in _box.keys) {
      final data = _box.get(key);
      if (data != null) {
        final vehicle =
            _mapToVehicle(jsonDecode(data as String) as Map<String, dynamic>);
        if (vehicle.isDefault) return vehicle;
      }
    }
    return null;
  }

  // Mapping helpers
  Vehicle _mapToVehicle(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'] as String,
      name: json['name'] as String,
      mode: TransportMode.values.firstWhere(
        (e) => e.name == json['mode'],
        orElse: () => TransportMode.car,
      ),
      fuelType: FuelType.values.firstWhere(
        (e) => e.name == json['fuelType'],
        orElse: () => FuelType.petrol,
      ),
      efficiencyKmPerL: json['efficiencyKmPerL'] != null
          ? (json['efficiencyKmPerL'] as num).toDouble()
          : null,
      efficiencyKmPerKg: json['efficiencyKmPerKg'] != null
          ? (json['efficiencyKmPerKg'] as num).toDouble()
          : null,
      efficiencyKwhPerKm: json['efficiencyKwhPerKm'] != null
          ? (json['efficiencyKwhPerKm'] as num).toDouble()
          : null,
      fuelPricePerUnit: json['fuelPricePerUnit'] != null
          ? (json['fuelPricePerUnit'] as num).toDouble()
          : null,
      ticketPrice: json['ticketPrice'] != null
          ? (json['ticketPrice'] as num).toDouble()
          : null,
      perKmRate: json['perKmRate'] != null
          ? (json['perKmRate'] as num).toDouble()
          : null,
      baseFare: json['baseFare'] != null
          ? (json['baseFare'] as num).toDouble()
          : null,
      parkingCostDaily: (json['parkingCostDaily'] as num?)?.toDouble() ?? 0,
      tollCostDaily: (json['tollCostDaily'] as num?)?.toDouble() ?? 0,
      batteryCapacityKwh: json['batteryCapacityKwh'] != null
          ? (json['batteryCapacityKwh'] as num).toDouble()
          : null,
      rangeKm:
          json['rangeKm'] != null ? (json['rangeKm'] as num).toDouble() : null,
      chargingRateKw: json['chargingRateKw'] != null
          ? (json['chargingRateKw'] as num).toDouble()
          : null,
      carpoolPersons: json['carpoolPersons'] as int?,
      iconName: json['iconName'] as String?,
      isDefault: json['isDefault'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> _mapFromVehicle(Vehicle vehicle) {
    return {
      'id': vehicle.id,
      'name': vehicle.name,
      'mode': vehicle.mode.name,
      'fuelType': vehicle.fuelType.name,
      'efficiencyKmPerL': vehicle.efficiencyKmPerL,
      'efficiencyKmPerKg': vehicle.efficiencyKmPerKg,
      'efficiencyKwhPerKm': vehicle.efficiencyKwhPerKm,
      'fuelPricePerUnit': vehicle.fuelPricePerUnit,
      'ticketPrice': vehicle.ticketPrice,
      'perKmRate': vehicle.perKmRate,
      'baseFare': vehicle.baseFare,
      'parkingCostDaily': vehicle.parkingCostDaily,
      'tollCostDaily': vehicle.tollCostDaily,
      'batteryCapacityKwh': vehicle.batteryCapacityKwh,
      'rangeKm': vehicle.rangeKm,
      'chargingRateKw': vehicle.chargingRateKw,
      'carpoolPersons': vehicle.carpoolPersons,
      'iconName': vehicle.iconName,
      'isDefault': vehicle.isDefault,
      'createdAt': vehicle.createdAt.toIso8601String(),
      'updatedAt': vehicle.updatedAt.toIso8601String(),
    };
  }
}
