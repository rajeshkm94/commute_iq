import 'package:hive_flutter/hive_flutter.dart';
import '../../features/commute_input/domain/entities/commute_route.dart';
import '../../features/commute_input/domain/entities/vehicle.dart';

/// Type ID constants for Hive adapters
class HiveTypeIds {
  HiveTypeIds._();

  static const int commuteRoute = 0;
  static const int vehicle = 1;
  static const int transportMode = 2;
  static const int fuelType = 3;
}

/// CommuteRoute adapter for Hive
class CommuteRouteAdapter extends TypeAdapter<CommuteRoute> {
  @override
  final int typeId = HiveTypeIds.commuteRoute;

  @override
  CommuteRoute read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CommuteRoute(
      id: fields[0] as String,
      name: fields[1] as String,
      distanceKm: fields[2] as double,
      startAddress: fields[3] as String?,
      endAddress: fields[4] as String?,
      startLat: fields[5] as double?,
      startLng: fields[6] as double?,
      endLat: fields[7] as double?,
      endLng: fields[8] as double?,
      trafficLevel: fields[9] as String?,
      isDefault: fields[10] as bool? ?? false,
      createdAt: fields[11] as DateTime? ?? DateTime.now(),
      updatedAt: fields[12] as DateTime? ?? DateTime.now(),
    );
  }

  @override
  void write(BinaryWriter writer, CommuteRoute obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.distanceKm)
      ..writeByte(3)
      ..write(obj.startAddress)
      ..writeByte(4)
      ..write(obj.endAddress)
      ..writeByte(5)
      ..write(obj.startLat)
      ..writeByte(6)
      ..write(obj.startLng)
      ..writeByte(7)
      ..write(obj.endLat)
      ..writeByte(8)
      ..write(obj.endLng)
      ..writeByte(9)
      ..write(obj.trafficLevel)
      ..writeByte(10)
      ..write(obj.isDefault)
      ..writeByte(11)
      ..write(obj.createdAt)
      ..writeByte(12)
      ..write(obj.updatedAt);
  }
}

/// Vehicle adapter for Hive
class VehicleAdapter extends TypeAdapter<Vehicle> {
  @override
  final int typeId = HiveTypeIds.vehicle;

  @override
  Vehicle read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Vehicle(
      id: fields[0] as String,
      name: fields[1] as String,
      mode: fields[2] as TransportMode,
      fuelType: fields[3] as FuelType,
      efficiencyKmPerL: fields[4] as double?,
      efficiencyKmPerKg: fields[5] as double?,
      efficiencyKwhPerKm: fields[6] as double?,
      fuelPricePerUnit: fields[7] as double?,
      ticketPrice: fields[8] as double?,
      perKmRate: fields[9] as double?,
      baseFare: fields[10] as double?,
      parkingCostDaily: (fields[11] as double?) ?? 0,
      tollCostDaily: (fields[12] as double?) ?? 0,
      batteryCapacityKwh: fields[13] as double?,
      rangeKm: fields[14] as double?,
      chargingRateKw: fields[15] as double?,
      carpoolPersons: fields[16] as int?,
      iconName: fields[17] as String?,
      isDefault: fields[18] as bool? ?? false,
      createdAt: fields[19] as DateTime? ?? DateTime.now(),
      updatedAt: fields[20] as DateTime? ?? DateTime.now(),
    );
  }

  @override
  void write(BinaryWriter writer, Vehicle obj) {
    writer
      ..writeByte(21)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.mode)
      ..writeByte(3)
      ..write(obj.fuelType)
      ..writeByte(4)
      ..write(obj.efficiencyKmPerL)
      ..writeByte(5)
      ..write(obj.efficiencyKmPerKg)
      ..writeByte(6)
      ..write(obj.efficiencyKwhPerKm)
      ..writeByte(7)
      ..write(obj.fuelPricePerUnit)
      ..writeByte(8)
      ..write(obj.ticketPrice)
      ..writeByte(9)
      ..write(obj.perKmRate)
      ..writeByte(10)
      ..write(obj.baseFare)
      ..writeByte(11)
      ..write(obj.parkingCostDaily)
      ..writeByte(12)
      ..write(obj.tollCostDaily)
      ..writeByte(13)
      ..write(obj.batteryCapacityKwh)
      ..writeByte(14)
      ..write(obj.rangeKm)
      ..writeByte(15)
      ..write(obj.chargingRateKw)
      ..writeByte(16)
      ..write(obj.carpoolPersons)
      ..writeByte(17)
      ..write(obj.iconName)
      ..writeByte(18)
      ..write(obj.isDefault)
      ..writeByte(19)
      ..write(obj.createdAt)
      ..writeByte(20)
      ..write(obj.updatedAt);
  }
}

/// TransportMode adapter for Hive
class TransportModeAdapter extends TypeAdapter<TransportMode> {
  @override
  final int typeId = HiveTypeIds.transportMode;

  @override
  TransportMode read(BinaryReader reader) {
    final index = reader.readByte();
    return TransportMode.values[index];
  }

  @override
  void write(BinaryWriter writer, TransportMode obj) {
    writer.writeByte(obj.index);
  }
}

/// FuelType adapter for Hive
class FuelTypeAdapter extends TypeAdapter<FuelType> {
  @override
  final int typeId = HiveTypeIds.fuelType;

  @override
  FuelType read(BinaryReader reader) {
    final index = reader.readByte();
    return FuelType.values[index];
  }

  @override
  void write(BinaryWriter writer, FuelType obj) {
    writer.writeByte(obj.index);
  }
}

/// Register all Hive adapters
void registerHiveAdapters() {
  Hive
    ..registerAdapter(CommuteRouteAdapter())
    ..registerAdapter(VehicleAdapter())
    ..registerAdapter(TransportModeAdapter())
    ..registerAdapter(FuelTypeAdapter());
}

/// Hive box names
class HiveBoxes {
  HiveBoxes._();

  static const String routes = 'routes';
  static const String vehicles = 'vehicles';
  static const String history = 'commute_history';
  static const String settings = 'settings';
}

/// Initialize Hive with adapters and open boxes
Future<void> initializeHive() async {
  await Hive.initFlutter();
  registerHiveAdapters();

  await Hive.openBox<CommuteRoute>(HiveBoxes.routes);
  await Hive.openBox<Vehicle>(HiveBoxes.vehicles);
}

/// Get Hive boxes
Box<CommuteRoute> get routesBox => Hive.box<CommuteRoute>(HiveBoxes.routes);
Box<Vehicle> get vehiclesBox => Hive.box<Vehicle>(HiveBoxes.vehicles);
