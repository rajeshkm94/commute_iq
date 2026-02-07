import '../../commute_input/domain/entities/commute_route.dart';
import '../../commute_input/domain/entities/vehicle.dart';

/// Result of cost calculation for a single vehicle/route combination
class CostCalculationResult {
  const CostCalculationResult({
    required this.vehicleId,
    required this.vehicleName,
    required this.routeId,
    required this.routeName,
    required this.mode,
    required this.distanceKm,
    required this.costPerKm,
    required this.dailyCost,
    required this.monthlyCost,
    required this.yearlyCost,
    required this.fixedCostsDaily,
    required this.workDaysPerMonth,
  });
  final String vehicleId;
  final String vehicleName;
  final String routeId;
  final String routeName;
  final TransportMode mode;
  final double distanceKm;
  final double costPerKm;
  final double dailyCost;
  final double monthlyCost;
  final double yearlyCost;
  final double fixedCostsDaily;
  final int workDaysPerMonth;

  /// Calculate savings compared to another result
  double savingsComparedTo(CostCalculationResult other) {
    return other.monthlyCost - monthlyCost;
  }

  /// Get yearly savings compared to another result
  double yearlySavingsComparedTo(CostCalculationResult other) {
    return other.yearlyCost - yearlyCost;
  }
}

/// Comparison result showing ranked options
class CommuteComparisonResult {
  const CommuteComparisonResult({
    required this.rankedOptions,
    required this.cheapestOption,
    this.fastestOption,
    required this.maxMonthlySavings,
    required this.maxYearlySavings,
  });
  final List<CostCalculationResult> rankedOptions;
  final CostCalculationResult cheapestOption;
  final CostCalculationResult? fastestOption;
  final double maxMonthlySavings;
  final double maxYearlySavings;
}

/// Local cost calculation engine - all calculations happen on-device
class CostCalculator {
  CostCalculator._();
  static final _instance = CostCalculator._();

  /// Get singleton instance
  static CostCalculator get instance => _instance;

  // ============ Static convenience methods for presentation layer ============

  /// Calculate daily cost (static helper)
  static double calculateDailyCost(Vehicle vehicle, double distanceKm,
      {int workDays = 22,}) {
    final fixedCosts = vehicle.parkingCostDaily + vehicle.tollCostDaily;
    final variableCost = distanceKm * 2 * vehicle.costPerKm;
    return variableCost + fixedCosts;
  }

  /// Calculate monthly cost (static helper)
  static double calculateMonthlyCost(Vehicle vehicle, double distanceKm,
      {int workDays = 22,}) {
    return calculateDailyCost(vehicle, distanceKm, workDays: workDays) *
        workDays;
  }

  /// Calculate yearly cost (static helper)
  static double calculateYearlyCost(Vehicle vehicle, double distanceKm,
      {int workDays = 22,}) {
    return calculateMonthlyCost(vehicle, distanceKm, workDays: workDays) * 12;
  }

  /// Calculate CO2 emissions (static helper) - returns kg per day
  static double calculateCO2Emissions(Vehicle vehicle, double distanceKm) {
    return _instance.estimateCO2Emissions(vehicle, distanceKm * 2);
  }

  /// Calculate calories burned (static helper) - for walk/cycle modes
  static double calculateCaloriesBurnedStatic(
      Vehicle vehicle, double distanceKm,
      {double weightKg = 70,}) {
    return _instance
        .calculateCaloriesBurned(vehicle.mode, distanceKm * 2, weightKg)
        .toDouble();
  }

  /// Calculate cost for a single vehicle and route combination
  ///
  /// Formulas:
  /// - DailyCost (Fuel) = (Distance * 2 * CostPerKm) + Tolls + Parking
  /// - DailyCost (EV) = (Distance * 2 * (EnergyConsumption_kWh_per_km * Cost_per_kWh)) + Tolls + Parking
  /// - MonthlyCost = DailyCost * WorkDaysPerMonth
  /// - YearlyCost = MonthlyCost * 12
  CostCalculationResult calculateCost({
    required CommuteRoute route,
    required Vehicle vehicle,
    required int workDaysPerMonth,
  }) {
    // Handle edge case: zero work days
    if (workDaysPerMonth <= 0) {
      return CostCalculationResult(
        vehicleId: vehicle.id,
        vehicleName: vehicle.name,
        routeId: route.id,
        routeName: route.name,
        mode: vehicle.mode,
        distanceKm: route.twoWayDistanceKm,
        costPerKm: 0,
        dailyCost: 0,
        monthlyCost: 0,
        yearlyCost: 0,
        fixedCostsDaily: 0,
        workDaysPerMonth: 0,
      );
    }

    final twoWayDistance = route.twoWayDistanceKm;
    double variableCost = 0;
    double costPerKm = 0;

    // Calculate variable cost based on vehicle type
    if (vehicle.isZeroCost) {
      // Walking or cycling - no cost
      variableCost = 0;
      costPerKm = 0;
    } else if (vehicle.isPublicTransport) {
      // Public transport - use ticket price
      variableCost = (vehicle.ticketPrice ?? 0) * 2; // Return journey
      // Calculate effective cost per km for comparison
      if (twoWayDistance > 0) {
        costPerKm = variableCost / twoWayDistance;
      }
    } else if (vehicle.mode == TransportMode.cab) {
      // Cab - base fare + per km rate
      final baseFare = vehicle.baseFare ?? 0;
      final perKmRate = vehicle.perKmRate ?? 0;
      variableCost =
          (baseFare + (perKmRate * route.distanceKm)) * 2; // Return journey
      costPerKm = perKmRate;
    } else if (vehicle.mode == TransportMode.carpool) {
      // Carpool - divide fuel cost by number of persons
      final persons = vehicle.carpoolPersons ?? 1;
      costPerKm = vehicle.costPerKm / persons;
      variableCost = twoWayDistance * costPerKm;
    } else {
      // Regular vehicle (car, bike, motorcycle)
      costPerKm = vehicle.costPerKm;
      variableCost = twoWayDistance * costPerKm;
    }

    // Fixed daily costs
    final fixedCosts = vehicle.parkingCostDaily + vehicle.tollCostDaily;

    // Calculate daily, monthly, yearly costs
    final dailyCost = variableCost + fixedCosts;
    final monthlyCost = dailyCost * workDaysPerMonth;
    final yearlyCost = monthlyCost * 12;

    return CostCalculationResult(
      vehicleId: vehicle.id,
      vehicleName: vehicle.name,
      routeId: route.id,
      routeName: route.name,
      mode: vehicle.mode,
      distanceKm: twoWayDistance,
      costPerKm: costPerKm,
      dailyCost: dailyCost,
      monthlyCost: monthlyCost,
      yearlyCost: yearlyCost,
      fixedCostsDaily: fixedCosts,
      workDaysPerMonth: workDaysPerMonth,
    );
  }

  /// Calculate and compare costs for multiple vehicles on a single route
  CommuteComparisonResult compareOptions({
    required CommuteRoute route,
    required List<Vehicle> vehicles,
    required int workDaysPerMonth,
  }) {
    if (vehicles.isEmpty) {
      throw ArgumentError('At least one vehicle is required');
    }

    // Calculate costs for all vehicles
    final results = vehicles.map((vehicle) {
      return calculateCost(
        route: route,
        vehicle: vehicle,
        workDaysPerMonth: workDaysPerMonth,
      );
    }).toList()
      ..sort((a, b) => a.monthlyCost.compareTo(b.monthlyCost));

    final cheapest = results.first;
    final mostExpensive = results.last;

    // Calculate max savings
    final maxMonthlySavings = mostExpensive.monthlyCost - cheapest.monthlyCost;
    final maxYearlySavings = mostExpensive.yearlyCost - cheapest.yearlyCost;

    return CommuteComparisonResult(
      rankedOptions: results,
      cheapestOption: cheapest,
      maxMonthlySavings: maxMonthlySavings,
      maxYearlySavings: maxYearlySavings,
    );
  }

  /// Calculate break-even distance where two vehicles have same cost
  double? calculateBreakEvenDistance(Vehicle vehicle1, Vehicle vehicle2) {
    // For vehicles with only fixed costs difference
    final cost1PerKm = vehicle1.costPerKm;
    final cost2PerKm = vehicle2.costPerKm;
    final fixed1 = vehicle1.parkingCostDaily + vehicle1.tollCostDaily;
    final fixed2 = vehicle2.parkingCostDaily + vehicle2.tollCostDaily;

    // If costs per km are the same, no break-even point
    if (cost1PerKm == cost2PerKm) return null;

    // Break-even distance: (fixed2 - fixed1) / (cost1PerKm - cost2PerKm)
    final breakEven = (fixed2 - fixed1) / (cost1PerKm - cost2PerKm);

    // Return only if positive (meaningful break-even)
    return breakEven > 0 ? breakEven : null;
  }

  /// Estimate CO2 emissions for a commute
  /// Returns kg of CO2 per day
  double estimateCO2Emissions(Vehicle vehicle, double dailyDistanceKm) {
    // Average CO2 emissions per km by fuel type (kg/km)
    const emissionsPerKm = {
      FuelType.petrol: 0.21,
      FuelType.diesel: 0.27,
      FuelType.cng: 0.18,
      FuelType.electric: 0.05, // Depends on electricity source
      FuelType.hybrid: 0.12,
      FuelType.none: 0.0,
    };

    // Adjust for mode
    double multiplier = 1;
    switch (vehicle.mode) {
      case TransportMode.bus:
        multiplier = 0.089 / 0.21; // Bus is more efficient per passenger
        break;
      case TransportMode.metro:
      case TransportMode.train:
        multiplier = 0.041 / 0.21; // Rail is very efficient
        break;
      case TransportMode.carpool:
        multiplier = 1.0 / (vehicle.carpoolPersons ?? 1);
        break;
      case TransportMode.motorcycle:
        multiplier = 0.8;
        break;
      default:
        multiplier = 1.0;
    }

    final baseEmission = emissionsPerKm[vehicle.fuelType] ?? 0.0;
    return dailyDistanceKm * baseEmission * multiplier;
  }

  /// Calculate calories burned for active transport modes
  int calculateCaloriesBurned(
      TransportMode mode, double distanceKm, double weightKg,) {
    // MET values (Metabolic Equivalent of Task)
    const metValues = {
      TransportMode.walk: 3.5,
      TransportMode.cycle: 7.5,
    };

    final met = metValues[mode];
    if (met == null) return 0;

    // Average speed assumptions
    final speedKmh = mode == TransportMode.walk ? 5.0 : 15.0;
    final durationHours = distanceKm / speedKmh;

    // Calories = MET * weight(kg) * duration(hours)
    return (met * weightKg * durationHours).round();
  }
}
