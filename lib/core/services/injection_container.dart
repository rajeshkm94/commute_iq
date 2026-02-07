import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/analysis/ai/ai_service.dart';
import '../../features/analysis/logic/cost_calculator.dart';
import '../../features/commute_input/data/datasources/route_local_datasource.dart';
import '../../features/commute_input/data/datasources/vehicle_local_datasource.dart';
import '../../features/commute_input/data/repositories/route_repository_impl.dart';
import '../../features/commute_input/data/repositories/vehicle_repository_impl.dart';
import '../../features/commute_input/domain/repositories/route_repository.dart';
import '../../features/commute_input/domain/repositories/vehicle_repository.dart';
import '../../features/safety/data/datasources/emergency_local_datasource.dart';
import '../../features/safety/data/repositories/emergency_repository_impl.dart';
import '../../features/safety/domain/repositories/emergency_repository.dart';
import '../constants/api_endpoints.dart';
import 'ad_service.dart';
import 'api_client.dart';
import 'connectivity_service.dart';
import 'crash_detection_service.dart';
import 'export_service.dart';
import 'google_maps_service.dart';
import 'iap_service.dart';
import 'local_storage.dart';
import 'weather_service.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // ============ External Services ============

  // SharedPreferences
  final sharedPreferences = await SharedPreferences.getInstance();
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      connectTimeout: ApiEndpoints.connectTimeout,
      receiveTimeout: ApiEndpoints.receiveTimeout,
      sendTimeout: ApiEndpoints.sendTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  final routesBox = await Hive.openBox<dynamic>('routes_box');
  final vehiclesBox = await Hive.openBox<dynamic>('vehicles_box');
  final historyBox = await Hive.openBox<dynamic>('history_box');
  final emergencyBox = await Hive.openBox<dynamic>('emergency_box');
  final settingsBox = await Hive.openBox<dynamic>('settings_box');

  // ============ Register All Services ============
  getIt
    // Singletons
    ..registerSingleton<SharedPreferences>(sharedPreferences)
    ..registerSingleton<Dio>(dio)
    ..registerSingleton<Box<dynamic>>(routesBox, instanceName: 'routes_box')
    ..registerSingleton<Box<dynamic>>(vehiclesBox, instanceName: 'vehicles_box',)
    ..registerSingleton<Box<dynamic>>(historyBox, instanceName: 'history_box')
    ..registerSingleton<Box<dynamic>>(emergencyBox, instanceName: 'emergency_box',)
    ..registerSingleton<Box<dynamic>>(settingsBox, instanceName: 'settings_box',)
    // Lazy Singletons - Core
    ..registerLazySingleton<Connectivity>(Connectivity.new)
    ..registerLazySingleton<LocalStorage>(() => LocalStorage(sharedPreferences))
    ..registerLazySingleton<ApiClient>(() => ApiClient(dio))
    ..registerLazySingleton<ConnectivityService>(() => ConnectivityService(getIt<Connectivity>()))
    ..registerLazySingleton<AdService>(AdService.new)
    ..registerLazySingleton<WeatherService>(() => WeatherService(getIt<Dio>()))
    ..registerLazySingleton<CrashDetectionService>(CrashDetectionService.new)
    ..registerLazySingleton<ExportService>(ExportService.new)
    ..registerLazySingleton<IapService>(() => IapService(getIt<LocalStorage>()))
    ..registerLazySingleton<GoogleMapsService>(() => GoogleMapsService(getIt<Dio>()))
    // Data Sources
    ..registerLazySingleton<RouteLocalDatasource>(() => RouteLocalDatasource(getIt<Box<dynamic>>(instanceName: 'routes_box'),))
    ..registerLazySingleton<VehicleLocalDatasource>(() => VehicleLocalDatasource(getIt<Box<dynamic>>(instanceName: 'vehicles_box'),))
    ..registerLazySingleton<EmergencyLocalDatasource>(() => EmergencyLocalDatasource(getIt<Box<dynamic>>(instanceName: 'emergency_box'),))
    // Repositories
    ..registerLazySingleton<RouteRepository>(() => RouteRepositoryImpl(getIt<RouteLocalDatasource>()))
    ..registerLazySingleton<VehicleRepository>(() => VehicleRepositoryImpl(getIt<VehicleLocalDatasource>()))
    ..registerLazySingleton<EmergencyRepository>(() => EmergencyRepositoryImpl(getIt<EmergencyLocalDatasource>()))
    // Services
    ..registerLazySingleton<CostCalculator>(() => CostCalculator.instance)
    ..registerLazySingleton<AiService>(() => AiService(getIt<ApiClient>(), getIt<LocalStorage>()));
}
