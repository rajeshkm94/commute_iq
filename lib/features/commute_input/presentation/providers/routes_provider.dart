import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/services/injection_container.dart';
import '../../domain/entities/commute_route.dart';
import '../../domain/repositories/route_repository.dart';

/// State for routes
class RoutesState {
  const RoutesState({
    this.routes = const [],
    this.isLoading = false,
    this.error,
  });
  final List<CommuteRoute> routes;
  final bool isLoading;
  final String? error;

  RoutesState copyWith({
    List<CommuteRoute>? routes,
    bool? isLoading,
    String? error,
  }) {
    return RoutesState(
      routes: routes ?? this.routes,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Routes notifier for managing routes state
class RoutesNotifier extends StateNotifier<RoutesState> {
  RoutesNotifier(this._repository) : super(const RoutesState()) {
    loadRoutes();
  }
  final RouteRepository _repository;

  Future<void> loadRoutes() async {
    state = state.copyWith(isLoading: true);

    final result = await _repository.getRoutes();

    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        error: failure.message,
      ),
      (routes) => state = state.copyWith(
        isLoading: false,
        routes: routes,
      ),
    );
  }

  Future<bool> addRoute({
    required String name,
    required double distanceKm,
    String? startAddress,
    String? endAddress,
    double? startLat,
    double? startLng,
    double? endLat,
    double? endLng,
    String? trafficLevel,
  }) async {
    final route = CommuteRoute(
      id: const Uuid().v4(),
      name: name,
      distanceKm: distanceKm,
      startAddress: startAddress,
      endAddress: endAddress,
      startLat: startLat,
      startLng: startLng,
      endLat: endLat,
      endLng: endLng,
      trafficLevel: trafficLevel,
      isDefault: state.routes.isEmpty, // First route is default
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final result = await _repository.saveRoute(route);

    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (savedRoute) {
        state = state.copyWith(
          routes: [...state.routes, savedRoute],
        );
        return true;
      },
    );
  }

  Future<bool> updateRoute(CommuteRoute route) async {
    final result = await _repository.updateRoute(route);

    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (updatedRoute) {
        state = state.copyWith(
          routes: state.routes.map((r) {
            return r.id == updatedRoute.id ? updatedRoute : r;
          }).toList(),
        );
        return true;
      },
    );
  }

  Future<bool> deleteRoute(String id) async {
    final result = await _repository.deleteRoute(id);

    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (_) {
        state = state.copyWith(
          routes: state.routes.where((r) => r.id != id).toList(),
        );
        return true;
      },
    );
  }

  Future<void> setDefaultRoute(String id) async {
    final result = await _repository.setDefaultRoute(id);

    result.fold(
      (failure) => state = state.copyWith(error: failure.message),
      (_) {
        state = state.copyWith(
          routes: state.routes.map((r) {
            return r.copyWith(
              isDefault: r.id == id,
              updatedAt: DateTime.now(),
            );
          }).toList(),
        );
      },
    );
  }

  CommuteRoute? getRouteById(String id) {
    try {
      return state.routes.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  CommuteRoute? get defaultRoute {
    try {
      return state.routes.firstWhere((r) => r.isDefault);
    } catch (_) {
      return state.routes.isNotEmpty ? state.routes.first : null;
    }
  }
}

/// Provider for routes
final routesProvider =
    StateNotifierProvider<RoutesNotifier, RoutesState>((ref) {
  return RoutesNotifier(getIt<RouteRepository>());
});

/// Provider for selected route
final selectedRouteProvider = StateProvider<CommuteRoute?>((ref) {
  final routes = ref.watch(routesProvider);
  if (routes.routes.isEmpty) return null;

  // Return default or first route
  try {
    return routes.routes.firstWhere((r) => r.isDefault);
  } catch (_) {
    return routes.routes.first;
  }
});
