import 'package:equatable/equatable.dart';

/// Route entity representing a commute route
class CommuteRoute extends Equatable {
  const CommuteRoute({
    required this.id,
    required this.name,
    required this.distanceKm,
    this.startAddress,
    this.endAddress,
    this.startLat,
    this.startLng,
    this.endLat,
    this.endLng,
    this.trafficLevel,
    this.isDefault = false,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create an empty route for placeholder purposes
  factory CommuteRoute.empty() {
    return CommuteRoute(
      id: '',
      name: '',
      distanceKm: 0,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  final String id;
  final String name;
  final double distanceKm; // One-way distance in kilometers
  final String? startAddress;
  final String? endAddress;
  final double? startLat;
  final double? startLng;
  final double? endLat;
  final double? endLng;
  final String? trafficLevel; // low, medium, high
  final bool isDefault;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Two-way distance (round trip)
  double get twoWayDistanceKm => distanceKm * 2;

  /// Create a copy with updated fields
  CommuteRoute copyWith({
    String? id,
    String? name,
    double? distanceKm,
    String? startAddress,
    String? endAddress,
    double? startLat,
    double? startLng,
    double? endLat,
    double? endLng,
    String? trafficLevel,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CommuteRoute(
      id: id ?? this.id,
      name: name ?? this.name,
      distanceKm: distanceKm ?? this.distanceKm,
      startAddress: startAddress ?? this.startAddress,
      endAddress: endAddress ?? this.endAddress,
      startLat: startLat ?? this.startLat,
      startLng: startLng ?? this.startLng,
      endLat: endLat ?? this.endLat,
      endLng: endLng ?? this.endLng,
      trafficLevel: trafficLevel ?? this.trafficLevel,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        distanceKm,
        startAddress,
        endAddress,
        startLat,
        startLng,
        endLat,
        endLng,
        trafficLevel,
        isDefault,
        createdAt,
        updatedAt,
      ];
}
