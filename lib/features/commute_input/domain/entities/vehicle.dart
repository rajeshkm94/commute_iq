import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Fuel types for vehicles
enum FuelType {
  petrol,
  diesel,
  cng,
  electric,
  hybrid,
  none, // For walking, cycling
}

/// Extension on FuelType to provide UI properties
extension FuelTypeExtension on FuelType {
  String get displayName {
    switch (this) {
      case FuelType.petrol:
        return 'Petrol';
      case FuelType.diesel:
        return 'Diesel';
      case FuelType.cng:
        return 'CNG';
      case FuelType.electric:
        return 'Electric';
      case FuelType.hybrid:
        return 'Hybrid';
      case FuelType.none:
        return 'None';
    }
  }

  bool get isElectric => this == FuelType.electric;
}

/// Transport mode category
enum TransportMode {
  car,
  bike,
  motorcycle,
  bus,
  metro,
  train,
  cab,
  walk,
  cycle,
  carpool,
  other,
}

/// Extension on TransportMode to provide UI properties
extension TransportModeExtension on TransportMode {
  String get displayName {
    switch (this) {
      case TransportMode.car:
        return 'Car';
      case TransportMode.bike:
        return 'Bike';
      case TransportMode.motorcycle:
        return 'Motorcycle';
      case TransportMode.bus:
        return 'Bus';
      case TransportMode.metro:
        return 'Metro';
      case TransportMode.train:
        return 'Train';
      case TransportMode.cab:
        return 'Cab';
      case TransportMode.walk:
        return 'Walk';
      case TransportMode.cycle:
        return 'Cycle';
      case TransportMode.carpool:
        return 'Carpool';
      case TransportMode.other:
        return 'Other';
    }
  }

  IconData get icon {
    switch (this) {
      case TransportMode.car:
        return Icons.directions_car;
      case TransportMode.bike:
        return Icons.pedal_bike;
      case TransportMode.motorcycle:
        return Icons.two_wheeler;
      case TransportMode.bus:
        return Icons.directions_bus;
      case TransportMode.metro:
        return Icons.subway;
      case TransportMode.train:
        return Icons.train;
      case TransportMode.cab:
        return Icons.local_taxi;
      case TransportMode.walk:
        return Icons.directions_walk;
      case TransportMode.cycle:
        return Icons.pedal_bike;
      case TransportMode.carpool:
        return Icons.people;
      case TransportMode.other:
        return Icons.commute;
    }
  }

  Color get color {
    switch (this) {
      case TransportMode.car:
        return Colors.blue;
      case TransportMode.bike:
        return Colors.green;
      case TransportMode.motorcycle:
        return Colors.orange;
      case TransportMode.bus:
        return Colors.purple;
      case TransportMode.metro:
        return Colors.indigo;
      case TransportMode.train:
        return Colors.teal;
      case TransportMode.cab:
        return Colors.amber;
      case TransportMode.walk:
        return Colors.lightGreen;
      case TransportMode.cycle:
        return Colors.cyan;
      case TransportMode.carpool:
        return Colors.deepPurple;
      case TransportMode.other:
        return Colors.grey;
    }
  }

  /// Whether this transport mode uses fuel
  bool get usesFuel {
    switch (this) {
      case TransportMode.walk:
      case TransportMode.cycle:
        return false;
      default:
        return true;
    }
  }

  /// Whether this is a public transport mode
  bool get isPublicTransport {
    return this == TransportMode.bus ||
        this == TransportMode.metro ||
        this == TransportMode.train;
  }
}

/// Vehicle entity representing a transport option
class Vehicle extends Equatable {
  const Vehicle({
    required this.id,
    required this.name,
    required this.mode,
    required this.fuelType,
    this.efficiencyKmPerL,
    this.efficiencyKmPerKg,
    this.efficiencyKwhPerKm,
    this.fuelPricePerUnit,
    this.ticketPrice,
    this.perKmRate,
    this.baseFare,
    this.parkingCostDaily = 0,
    this.tollCostDaily = 0,
    this.batteryCapacityKwh,
    this.rangeKm,
    this.chargingRateKw,
    this.carpoolPersons,
    this.iconName,
    this.isDefault = false,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create an empty vehicle for placeholder purposes
  factory Vehicle.empty() {
    return Vehicle(
      id: '',
      name: '',
      mode: TransportMode.car,
      fuelType: FuelType.none,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  final String id;
  final String name;
  final TransportMode mode;
  final FuelType fuelType;

  // Efficiency metrics
  final double? efficiencyKmPerL; // km per liter (petrol/diesel)
  final double? efficiencyKmPerKg; // km per kg (CNG)
  final double? efficiencyKwhPerKm; // kWh per km (EV)

  // Cost factors
  final double? fuelPricePerUnit; // Price per liter/kg/kWh
  final double? ticketPrice; // For public transport
  final double? perKmRate; // For cabs
  final double? baseFare; // Base fare for cabs/autos

  // Fixed costs
  final double parkingCostDaily;
  final double tollCostDaily;

  // EV specific
  final double? batteryCapacityKwh;
  final double? rangeKm;
  final double? chargingRateKw;

  // Carpool
  final int? carpoolPersons;

  // Meta
  final String? iconName;
  final bool isDefault;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Calculate cost per kilometer based on fuel type
  double get costPerKm {
    switch (fuelType) {
      case FuelType.petrol:
      case FuelType.diesel:
        if (efficiencyKmPerL != null &&
            efficiencyKmPerL! > 0 &&
            fuelPricePerUnit != null) {
          return fuelPricePerUnit! / efficiencyKmPerL!;
        }
        return 0;

      case FuelType.cng:
        if (efficiencyKmPerKg != null &&
            efficiencyKmPerKg! > 0 &&
            fuelPricePerUnit != null) {
          return fuelPricePerUnit! / efficiencyKmPerKg!;
        }
        return 0;

      case FuelType.electric:
        if (efficiencyKwhPerKm != null && fuelPricePerUnit != null) {
          return efficiencyKwhPerKm! * fuelPricePerUnit!;
        }
        return 0;

      case FuelType.hybrid:
        // Assume 60% petrol, 40% electric savings
        if (efficiencyKmPerL != null &&
            efficiencyKmPerL! > 0 &&
            fuelPricePerUnit != null) {
          return (fuelPricePerUnit! / efficiencyKmPerL!) * 0.6;
        }
        return 0;

      case FuelType.none:
        return 0;
    }
  }

  /// Check if this is a public transport mode
  bool get isPublicTransport {
    return mode == TransportMode.bus ||
        mode == TransportMode.metro ||
        mode == TransportMode.train;
  }

  /// Check if this is a zero-cost mode
  bool get isZeroCost {
    return mode == TransportMode.walk || mode == TransportMode.cycle;
  }

  /// Get display icon
  String get displayIcon {
    if (iconName != null) return iconName!;

    switch (mode) {
      case TransportMode.car:
        return '🚗';
      case TransportMode.bike:
      case TransportMode.cycle:
        return '🚲';
      case TransportMode.motorcycle:
        return '🏍️';
      case TransportMode.bus:
        return '🚌';
      case TransportMode.metro:
        return '🚇';
      case TransportMode.train:
        return '🚆';
      case TransportMode.cab:
        return '🚕';
      case TransportMode.walk:
        return '🚶';
      case TransportMode.carpool:
        return '🚗👥';
      case TransportMode.other:
        return '🚐';
    }
  }

  Vehicle copyWith({
    String? id,
    String? name,
    TransportMode? mode,
    FuelType? fuelType,
    double? efficiencyKmPerL,
    double? efficiencyKmPerKg,
    double? efficiencyKwhPerKm,
    double? fuelPricePerUnit,
    double? ticketPrice,
    double? perKmRate,
    double? baseFare,
    double? parkingCostDaily,
    double? tollCostDaily,
    double? batteryCapacityKwh,
    double? rangeKm,
    double? chargingRateKw,
    int? carpoolPersons,
    String? iconName,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Vehicle(
      id: id ?? this.id,
      name: name ?? this.name,
      mode: mode ?? this.mode,
      fuelType: fuelType ?? this.fuelType,
      efficiencyKmPerL: efficiencyKmPerL ?? this.efficiencyKmPerL,
      efficiencyKmPerKg: efficiencyKmPerKg ?? this.efficiencyKmPerKg,
      efficiencyKwhPerKm: efficiencyKwhPerKm ?? this.efficiencyKwhPerKm,
      fuelPricePerUnit: fuelPricePerUnit ?? this.fuelPricePerUnit,
      ticketPrice: ticketPrice ?? this.ticketPrice,
      perKmRate: perKmRate ?? this.perKmRate,
      baseFare: baseFare ?? this.baseFare,
      parkingCostDaily: parkingCostDaily ?? this.parkingCostDaily,
      tollCostDaily: tollCostDaily ?? this.tollCostDaily,
      batteryCapacityKwh: batteryCapacityKwh ?? this.batteryCapacityKwh,
      rangeKm: rangeKm ?? this.rangeKm,
      chargingRateKw: chargingRateKw ?? this.chargingRateKw,
      carpoolPersons: carpoolPersons ?? this.carpoolPersons,
      iconName: iconName ?? this.iconName,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        mode,
        fuelType,
        efficiencyKmPerL,
        efficiencyKmPerKg,
        efficiencyKwhPerKm,
        fuelPricePerUnit,
        ticketPrice,
        perKmRate,
        baseFare,
        parkingCostDaily,
        tollCostDaily,
        batteryCapacityKwh,
        rangeKm,
        chargingRateKw,
        carpoolPersons,
        iconName,
        isDefault,
        createdAt,
        updatedAt,
      ];
}
