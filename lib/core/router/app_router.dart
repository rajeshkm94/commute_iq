import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/analysis/presentation/pages/calculator_page.dart';
import '../../features/analysis/presentation/pages/results_page.dart';
import '../../features/commute_input/domain/entities/commute_route.dart';
import '../../features/commute_input/domain/entities/vehicle.dart';
import '../../features/commute_input/presentation/pages/add_route_page.dart';
import '../../features/commute_input/presentation/pages/add_vehicle_page.dart';
import '../../features/commute_input/presentation/pages/routes_page.dart';
import '../../features/commute_input/presentation/pages/vehicles_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/history/presentation/pages/history_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/safety/presentation/pages/emergency_contacts_page.dart';
import '../../features/settings/presentation/pages/language_page.dart';
import '../../features/settings/presentation/pages/pro_upgrade_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../services/injection_container.dart';
import '../services/local_storage.dart';

/// Route names
class Routes {
  Routes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String dashboard = '/dashboard';
  static const String routes = '/routes';
  static const String addRoute = '/routes/add';
  static const String editRoute = '/routes/edit/:id';
  static const String vehicles = '/vehicles';
  static const String addVehicle = '/vehicles/add';
  static const String editVehicle = '/vehicles/edit/:id';
  static const String calculator = '/calculator';
  static const String results = '/results';
  static const String settings = '/settings';
  static const String proUpgrade = '/settings/pro';
  static const String language = '/settings/language';
  static const String emergencyContacts = '/settings/emergency';
  static const String history = '/history';
}

/// App router provider
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: Routes.splash,
    debugLogDiagnostics: true,
    routes: [
      // Splash Screen
      GoRoute(
        path: Routes.splash,
        name: 'splash',
        builder: (context, state) => const SplashPage(),
      ),

      // Onboarding
      GoRoute(
        path: Routes.onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),

      // Dashboard (Main Home)
      GoRoute(
        path: Routes.dashboard,
        name: 'dashboard',
        builder: (context, state) => const DashboardPage(),
      ),

      // Routes Management
      GoRoute(
        path: Routes.routes,
        name: 'routes',
        builder: (context, state) => const RoutesPage(),
      ),
      GoRoute(
        path: Routes.addRoute,
        name: 'addRoute',
        builder: (context, state) => const AddRoutePage(),
      ),
      GoRoute(
        path: Routes.editRoute,
        name: 'editRoute',
        builder: (context, state) {
          final routeId = state.pathParameters['id'];
          return AddRoutePage(routeId: routeId);
        },
      ),

      // Vehicles Management
      GoRoute(
        path: Routes.vehicles,
        name: 'vehicles',
        builder: (context, state) => const VehiclesPage(),
      ),
      GoRoute(
        path: Routes.addVehicle,
        name: 'addVehicle',
        builder: (context, state) => const AddVehiclePage(),
      ),
      GoRoute(
        path: Routes.editVehicle,
        name: 'editVehicle',
        builder: (context, state) {
          final vehicleId = state.pathParameters['id'];
          return AddVehiclePage(vehicleId: vehicleId);
        },
      ),

      // Calculator
      GoRoute(
        path: Routes.calculator,
        name: 'calculator',
        builder: (context, state) => const CalculatorPage(),
      ),

      // Results
      GoRoute(
        path: Routes.results,
        name: 'results',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          if (extra == null) {
            // Redirect to calculator if no data
            return const CalculatorPage();
          }
          return ResultsPage(
            route: extra['route'] as CommuteRoute,
            vehicles: extra['vehicles'] as List<Vehicle>,
            workDaysPerMonth: (extra['workDaysPerMonth'] ?? 22) as int,
            includeRoundTrip: (extra['includeRoundTrip'] ?? true) as bool,
          );
        },
      ),

      // Settings
      GoRoute(
        path: Routes.settings,
        name: 'settings',
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: Routes.proUpgrade,
        name: 'proUpgrade',
        builder: (context, state) => const ProUpgradePage(),
      ),
      GoRoute(
        path: Routes.language,
        name: 'language',
        builder: (context, state) => const LanguagePage(),
      ),
      GoRoute(
        path: Routes.emergencyContacts,
        name: 'emergencyContacts',
        builder: (context, state) => const EmergencyContactsPage(),
      ),

      // History
      GoRoute(
        path: Routes.history,
        name: 'history',
        builder: (context, state) => const HistoryPage(),
      ),
    ],

    // Error page
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              state.uri.toString(),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(Routes.dashboard),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),

    // Redirect logic
    redirect: (context, state) {
      final localStorage = getIt<LocalStorage>();
      final isOnboardingComplete = localStorage.isOnboardingComplete();
      final isSplash = state.matchedLocation == Routes.splash;
      final isOnboarding = state.matchedLocation == Routes.onboarding;

      // Always allow splash and onboarding
      if (isSplash || isOnboarding) {
        return null;
      }

      // If onboarding not complete, redirect to onboarding
      if (!isOnboardingComplete) {
        return Routes.onboarding;
      }

      return null;
    },
  );
});
