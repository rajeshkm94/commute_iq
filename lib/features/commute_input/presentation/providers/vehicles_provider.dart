import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/services/injection_container.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/repositories/vehicle_repository.dart';

/// State for vehicles
class VehiclesState {
  const VehiclesState({
    this.vehicles = const [],
    this.isLoading = false,
    this.error,
  });
  final List<Vehicle> vehicles;
  final bool isLoading;
  final String? error;

  VehiclesState copyWith({
    List<Vehicle>? vehicles,
    bool? isLoading,
    String? error,
  }) {
    return VehiclesState(
      vehicles: vehicles ?? this.vehicles,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Vehicles notifier for managing vehicles state
class VehiclesNotifier extends StateNotifier<VehiclesState> {
  VehiclesNotifier(this._repository) : super(const VehiclesState()) {
    loadVehicles();
  }
  final VehicleRepository _repository;

  Future<void> loadVehicles() async {
    state = state.copyWith(isLoading: true);

    final result = await _repository.getVehicles();

    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        error: failure.message,
      ),
      (vehicles) => state = state.copyWith(
        isLoading: false,
        vehicles: vehicles,
      ),
    );
  }

  Future<bool> addVehicle({
    required String name,
    required TransportMode mode,
    required FuelType fuelType,
    double? efficiencyKmPerL,
    double? efficiencyKmPerKg,
    double? efficiencyKwhPerKm,
    double? fuelPricePerUnit,
    double? ticketPrice,
    double? perKmRate,
    double? baseFare,
    double parkingCostDaily = 0,
    double tollCostDaily = 0,
    double? batteryCapacityKwh,
    double? rangeKm,
    double? chargingRateKw,
    int? carpoolPersons,
    String? iconName,
  }) async {
    final vehicle = Vehicle(
      id: const Uuid().v4(),
      name: name,
      mode: mode,
      fuelType: fuelType,
      efficiencyKmPerL: efficiencyKmPerL,
      efficiencyKmPerKg: efficiencyKmPerKg,
      efficiencyKwhPerKm: efficiencyKwhPerKm,
      fuelPricePerUnit: fuelPricePerUnit,
      ticketPrice: ticketPrice,
      perKmRate: perKmRate,
      baseFare: baseFare,
      parkingCostDaily: parkingCostDaily,
      tollCostDaily: tollCostDaily,
      batteryCapacityKwh: batteryCapacityKwh,
      rangeKm: rangeKm,
      chargingRateKw: chargingRateKw,
      carpoolPersons: carpoolPersons,
      iconName: iconName,
      isDefault: state.vehicles.isEmpty,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final result = await _repository.saveVehicle(vehicle);

    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (savedVehicle) {
        state = state.copyWith(
          vehicles: [...state.vehicles, savedVehicle],
        );
        return true;
      },
    );
  }

  Future<bool> updateVehicle(Vehicle vehicle) async {
    final result = await _repository.updateVehicle(vehicle);

    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (updatedVehicle) {
        state = state.copyWith(
          vehicles: state.vehicles.map((v) {
            return v.id == updatedVehicle.id ? updatedVehicle : v;
          }).toList(),
        );
        return true;
      },
    );
  }

  Future<bool> deleteVehicle(String id) async {
    final result = await _repository.deleteVehicle(id);

    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (_) {
        state = state.copyWith(
          vehicles: state.vehicles.where((v) => v.id != id).toList(),
        );
        return true;
      },
    );
  }

  Future<void> setDefaultVehicle(String id) async {
    final result = await _repository.setDefaultVehicle(id);

    result.fold(
      (failure) => state = state.copyWith(error: failure.message),
      (_) {
        state = state.copyWith(
          vehicles: state.vehicles.map((v) {
            return v.copyWith(
              isDefault: v.id == id,
              updatedAt: DateTime.now(),
            );
          }).toList(),
        );
      },
    );
  }

  Vehicle? getVehicleById(String id) {
    try {
      return state.vehicles.firstWhere((v) => v.id == id);
    } catch (_) {
      return null;
    }
  }

  List<Vehicle> getVehiclesByMode(TransportMode mode) {
    return state.vehicles.where((v) => v.mode == mode).toList();
  }

  Vehicle? get defaultVehicle {
    try {
      return state.vehicles.firstWhere((v) => v.isDefault);
    } catch (_) {
      return state.vehicles.isNotEmpty ? state.vehicles.first : null;
    }
  }
}

/// Provider for vehicles
final vehiclesProvider =
    StateNotifierProvider<VehiclesNotifier, VehiclesState>((ref) {
  return VehiclesNotifier(getIt<VehicleRepository>());
});

/// Provider for selected vehicles (for comparison)
final selectedVehiclesProvider = StateProvider<List<Vehicle>>((ref) {
  return [];
});
