import 'package:commute_iq/features/analysis/logic/cost_calculator.dart';
import 'package:commute_iq/features/commute_input/domain/entities/vehicle.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CostCalculator', () {
    group('calculateDailyCost', () {
      test('should calculate daily cost for petrol car correctly', () {
        // Arrange
        final vehicle = Vehicle(
          id: '1',
          name: 'Test Car',
          mode: TransportMode.car,
          fuelType: FuelType.petrol,
          efficiencyKmPerL: 15,
          fuelPricePerUnit: 100,
          parkingCostDaily: 50,
          tollCostDaily: 30,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        const distanceKm = 30.0;

        // Act
        final result = CostCalculator.calculateDailyCost(vehicle, distanceKm);

        // Assert
        // costPerKm = 100 / 15 = 6.67
        // variableCost = 30 * 2 * 6.67 = 400
        // fixedCosts = 50 + 30 = 80
        // total = 400 + 80 = 480
        expect(result, closeTo(480.0, 1.0));
      });

      test('should calculate daily cost for electric vehicle correctly', () {
        // Arrange
        final vehicle = Vehicle(
          id: '2',
          name: 'Test EV',
          mode: TransportMode.car,
          fuelType: FuelType.electric,
          efficiencyKwhPerKm: 0.15, // 0.15 kWh per km
          fuelPricePerUnit: 8, // Rs per kWh
          parkingCostDaily: 50,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        const distanceKm = 30.0;

        // Act
        final result = CostCalculator.calculateDailyCost(vehicle, distanceKm);

        // Assert
        // costPerKm = 0.15 * 8 = 1.2
        // variableCost = 30 * 2 * 1.2 = 72
        // fixedCosts = 50 + 0 = 50
        // total = 72 + 50 = 122
        expect(result, closeTo(122.0, 1.0));
      });

      test('should return 0 for walking', () {
        // Arrange
        final vehicle = Vehicle(
          id: '3',
          name: 'Walking',
          mode: TransportMode.walk,
          fuelType: FuelType.none,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        const distanceKm = 5.0;

        // Act
        final result = CostCalculator.calculateDailyCost(vehicle, distanceKm);

        // Assert
        expect(result, equals(0.0));
      });

      test('should return 0 for cycling', () {
        // Arrange
        final vehicle = Vehicle(
          id: '4',
          name: 'Bicycle',
          mode: TransportMode.cycle,
          fuelType: FuelType.none,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        const distanceKm = 10.0;

        // Act
        final result = CostCalculator.calculateDailyCost(vehicle, distanceKm);

        // Assert
        expect(result, equals(0.0));
      });

      test('should calculate daily cost for bus with ticket price', () {
        // Arrange
        final vehicle = Vehicle(
          id: '5',
          name: 'City Bus',
          mode: TransportMode.bus,
          fuelType: FuelType.none,
          ticketPrice: 25, // One-way ticket price
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        const distanceKm = 20.0;

        // Act
        final result = CostCalculator.calculateDailyCost(vehicle, distanceKm);

        // Assert
        // Public transport uses ticketPrice * 2 for round trip
        expect(result, closeTo(50.0, 1.0));
      });
    });

    group('calculateMonthlyCost', () {
      test('should calculate monthly cost correctly', () {
        // Arrange
        final vehicle = Vehicle(
          id: '1',
          name: 'Test Car',
          mode: TransportMode.car,
          fuelType: FuelType.petrol,
          efficiencyKmPerL: 15,
          fuelPricePerUnit: 100,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        const distanceKm = 30.0;

        // Act
        final result = CostCalculator.calculateMonthlyCost(vehicle, distanceKm);

        // Assert
        // dailyCost = 30 * 2 * (100/15) = 400
        // monthlyCost = 400 * 22 = 8800
        expect(result, closeTo(8800.0, 10.0));
      });

      test('should calculate monthly cost for metro with ticket price', () {
        // Arrange
        final vehicle = Vehicle(
          id: '5',
          name: 'Metro',
          mode: TransportMode.metro,
          fuelType: FuelType.none,
          ticketPrice: 30,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        const distanceKm = 15.0;

        // Act
        final result = CostCalculator.calculateMonthlyCost(vehicle, distanceKm);

        // Assert
        // Daily = 30 * 2 = 60
        // Monthly = 60 * 22 = 1320
        expect(result, closeTo(1320.0, 10.0));
      });
    });

    group('calculateYearlyCost', () {
      test('should calculate yearly cost as monthly * 12', () {
        // Arrange
        final vehicle = Vehicle(
          id: '1',
          name: 'Test Car',
          mode: TransportMode.car,
          fuelType: FuelType.petrol,
          efficiencyKmPerL: 15,
          fuelPricePerUnit: 100,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        const distanceKm = 30.0;

        // Act
        final monthlyCost =
            CostCalculator.calculateMonthlyCost(vehicle, distanceKm);
        final yearlyCost =
            CostCalculator.calculateYearlyCost(vehicle, distanceKm);

        // Assert
        expect(yearlyCost, closeTo(monthlyCost * 12, 0.01));
      });
    });

    group('calculateCO2Emissions', () {
      test('should return correct CO2 for petrol car', () {
        // Arrange
        final vehicle = Vehicle(
          id: '1',
          name: 'Petrol Car',
          mode: TransportMode.car,
          fuelType: FuelType.petrol,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        const distanceKm = 100.0;

        // Act
        final result =
            CostCalculator.calculateCO2Emissions(vehicle, distanceKm);

        // Assert
        // Petrol car: 0.21 kg/km * 100 * 2 = 42 kg
        expect(result, closeTo(42.0, 5.0));
      });

      test('should return 0 for walking', () {
        // Arrange
        final vehicle = Vehicle(
          id: '2',
          name: 'Walking',
          mode: TransportMode.walk,
          fuelType: FuelType.none,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        const distanceKm = 5.0;

        // Act
        final result =
            CostCalculator.calculateCO2Emissions(vehicle, distanceKm);

        // Assert
        expect(result, equals(0.0));
      });
    });

    group('calculateCaloriesBurnedStatic', () {
      test('should calculate calories for walking', () {
        // Arrange
        final vehicle = Vehicle(
          id: '1',
          name: 'Walking',
          mode: TransportMode.walk,
          fuelType: FuelType.none,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        const distanceKm = 5.0;

        // Act
        final result =
            CostCalculator.calculateCaloriesBurnedStatic(vehicle, distanceKm);

        // Assert
        // Walking: MET 3.5, 5km at 5km/h = 1 hour, 70kg * 3.5 * 1 * 2 (round trip) = 490 kcal
        expect(result, greaterThan(0.0));
      });

      test('should calculate calories for cycling', () {
        // Arrange
        final vehicle = Vehicle(
          id: '2',
          name: 'Cycling',
          mode: TransportMode.cycle,
          fuelType: FuelType.none,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        const distanceKm = 10.0;

        // Act
        final result =
            CostCalculator.calculateCaloriesBurnedStatic(vehicle, distanceKm);

        // Assert
        // Cycling burns calories
        expect(result, greaterThan(0.0));
      });

      test('should return 0 for motorized transport', () {
        // Arrange
        final vehicle = Vehicle(
          id: '3',
          name: 'Car',
          mode: TransportMode.car,
          fuelType: FuelType.petrol,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        const distanceKm = 30.0;

        // Act
        final result =
            CostCalculator.calculateCaloriesBurnedStatic(vehicle, distanceKm);

        // Assert
        expect(result, equals(0.0));
      });
    });
  });
}
