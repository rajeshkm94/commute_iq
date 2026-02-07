import 'package:commute_iq/features/commute_input/domain/entities/vehicle.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Vehicle', () {
    test('should create a valid vehicle', () {
      final vehicle = Vehicle(
        id: '1',
        name: 'My Car',
        mode: TransportMode.car,
        fuelType: FuelType.petrol,
        efficiencyKmPerL: 15,
        fuelPricePerUnit: 100,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(vehicle.id, '1');
      expect(vehicle.name, 'My Car');
      expect(vehicle.mode, TransportMode.car);
      expect(vehicle.fuelType, FuelType.petrol);
      expect(vehicle.efficiencyKmPerL, 15.0);
    });

    test('should create empty vehicle', () {
      final vehicle = Vehicle.empty();

      expect(vehicle.id, isEmpty);
      expect(vehicle.mode, TransportMode.car);
    });

    test('copyWith should create new instance with updated values', () {
      final original = Vehicle(
        id: '1',
        name: 'My Car',
        mode: TransportMode.car,
        fuelType: FuelType.petrol,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final updated = original.copyWith(name: 'New Name');

      expect(updated.id, original.id);
      expect(updated.name, 'New Name');
      expect(updated.mode, original.mode);
    });
  });

  group('TransportMode', () {
    test('usesFuel should return true for motorized vehicles', () {
      expect(TransportMode.car.usesFuel, isTrue);
      expect(TransportMode.motorcycle.usesFuel, isTrue);
      expect(TransportMode.bike.usesFuel, isTrue);
    });

    test('usesFuel should return false for non-motorized vehicles', () {
      expect(TransportMode.walk.usesFuel, isFalse);
      expect(TransportMode.cycle.usesFuel, isFalse);
    });

    test('isPublicTransport should return true for public transport', () {
      expect(TransportMode.bus.isPublicTransport, isTrue);
      expect(TransportMode.train.isPublicTransport, isTrue);
      expect(TransportMode.metro.isPublicTransport, isTrue);
    });

    test('isPublicTransport should return false for private transport', () {
      expect(TransportMode.car.isPublicTransport, isFalse);
      expect(TransportMode.motorcycle.isPublicTransport, isFalse);
      expect(TransportMode.walk.isPublicTransport, isFalse);
    });

    test('displayName should return human-readable name', () {
      expect(TransportMode.car.displayName, 'Car');
      expect(TransportMode.motorcycle.displayName, 'Motorcycle');
      expect(TransportMode.cab.displayName, 'Cab');
    });
  });

  group('FuelType', () {
    test('isElectric should return true only for electric', () {
      expect(FuelType.electric.isElectric, isTrue);
      expect(FuelType.petrol.isElectric, isFalse);
      expect(FuelType.diesel.isElectric, isFalse);
      expect(FuelType.hybrid.isElectric, isFalse);
    });

    test('displayName should return human-readable name', () {
      expect(FuelType.petrol.displayName, 'Petrol');
      expect(FuelType.diesel.displayName, 'Diesel');
      expect(FuelType.cng.displayName, 'CNG');
      expect(FuelType.electric.displayName, 'Electric');
    });
  });
}
