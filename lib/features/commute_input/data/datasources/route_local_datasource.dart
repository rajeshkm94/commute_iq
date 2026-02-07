import 'dart:convert';
import 'package:hive/hive.dart';
import '../../domain/entities/commute_route.dart';

/// Local data source for routes using Hive
class RouteLocalDatasource {
  RouteLocalDatasource(this._box);
  final Box<dynamic> _box;

  /// Get all routes
  Future<List<CommuteRoute>> getRoutes() async {
    final routes = <CommuteRoute>[];

    for (final key in _box.keys) {
      final data = _box.get(key);
      if (data != null) {
        routes.add(
            _mapToRoute(jsonDecode(data as String) as Map<String, dynamic>,),);
      }
    }

    // Sort by creation date
    routes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return routes;
  }

  /// Get route by ID
  Future<CommuteRoute?> getRouteById(String id) async {
    final data = _box.get(id);
    if (data == null) return null;
    return _mapToRoute(jsonDecode(data as String) as Map<String, dynamic>);
  }

  /// Save route
  Future<void> saveRoute(CommuteRoute route) async {
    await _box.put(route.id, jsonEncode(_mapFromRoute(route)));
  }

  /// Delete route
  Future<void> deleteRoute(String id) async {
    await _box.delete(id);
  }

  /// Set default route
  Future<void> setDefaultRoute(String id) async {
    // First, unset all defaults
    for (final key in _box.keys) {
      final data = _box.get(key);
      if (data != null) {
        final route =
            _mapToRoute(jsonDecode(data as String) as Map<String, dynamic>);
        if (route.isDefault) {
          await saveRoute(
              route.copyWith(isDefault: false, updatedAt: DateTime.now(),),);
        }
      }
    }

    // Set new default
    final route = await getRouteById(id);
    if (route != null) {
      await saveRoute(
          route.copyWith(isDefault: true, updatedAt: DateTime.now(),),);
    }
  }

  /// Get default route
  Future<CommuteRoute?> getDefaultRoute() async {
    for (final key in _box.keys) {
      final data = _box.get(key);
      if (data != null) {
        final route =
            _mapToRoute(jsonDecode(data as String) as Map<String, dynamic>);
        if (route.isDefault) return route;
      }
    }
    return null;
  }

  // Mapping helpers
  CommuteRoute _mapToRoute(Map<String, dynamic> json) {
    return CommuteRoute(
      id: json['id'] as String,
      name: json['name'] as String,
      distanceKm: (json['distanceKm'] as num).toDouble(),
      startAddress: json['startAddress'] as String?,
      endAddress: json['endAddress'] as String?,
      startLat: json['startLat'] != null
          ? (json['startLat'] as num).toDouble()
          : null,
      startLng: json['startLng'] != null
          ? (json['startLng'] as num).toDouble()
          : null,
      endLat:
          json['endLat'] != null ? (json['endLat'] as num).toDouble() : null,
      endLng:
          json['endLng'] != null ? (json['endLng'] as num).toDouble() : null,
      trafficLevel: json['trafficLevel'] as String?,
      isDefault: json['isDefault'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> _mapFromRoute(CommuteRoute route) {
    return {
      'id': route.id,
      'name': route.name,
      'distanceKm': route.distanceKm,
      'startAddress': route.startAddress,
      'endAddress': route.endAddress,
      'startLat': route.startLat,
      'startLng': route.startLng,
      'endLat': route.endLat,
      'endLng': route.endLng,
      'trafficLevel': route.trafficLevel,
      'isDefault': route.isDefault,
      'createdAt': route.createdAt.toIso8601String(),
      'updatedAt': route.updatedAt.toIso8601String(),
    };
  }
}
