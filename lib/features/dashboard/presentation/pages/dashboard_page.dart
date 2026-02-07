import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/injection_container.dart';
import '../../../../core/services/local_storage.dart';
import '../../../../shared/widgets/ad_widgets.dart';
import '../../../../shared/widgets/custom_card.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../commute_input/presentation/providers/routes_provider.dart';
import '../../../commute_input/presentation/providers/vehicles_provider.dart';

/// Main dashboard page
class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  final LocalStorage _localStorage = getIt<LocalStorage>();
  int _selectedNavIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPro = _localStorage.isProUser();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.route,
              color: theme.colorScheme.primary,
              size: 28,
            ),
            const SizedBox(width: 8),
            const Text('CommuteIQ'),
          ],
        ),
        actions: [
          if (!isPro)
            TextButton.icon(
              onPressed: () => context.push(Routes.proUpgrade),
              icon: const Icon(Icons.star, color: Colors.amber, size: 18),
              label: Text(
                'PRO',
                style: TextStyle(
                  color: Colors.amber.shade700,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(Routes.settings),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: AdContainer(
        showAd: !isPro,
        child: RefreshIndicator(
          onRefresh: _refreshData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppConstants.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildQuickActions(context),
                const SizedBox(height: 24),
                _buildSummarySection(context),
                const SizedBox(height: 24),
                _buildRecentActivity(context),
                const SizedBox(height: 24),
                _buildAiInsights(context),
                const SizedBox(height: 100), // Space for FAB
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.calculator),
        icon: const Icon(Icons.calculate),
        label: const Text('Calculate'),
        tooltip: 'Calculate Commute Cost',
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedNavIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedNavIndex = index);
          _onNavTap(index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.route_outlined),
            selectedIcon: Icon(Icons.route),
            label: 'Routes',
          ),
          NavigationDestination(
            icon: Icon(Icons.directions_car_outlined),
            selectedIcon: Icon(Icons.directions_car),
            label: 'Vehicles',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
        ],
      ),
    );
  }

  void _onNavTap(int index) {
    switch (index) {
      case 0:
        // Already on home
        break;
      case 1:
        context.push(Routes.routes);
        break;
      case 2:
        context.push(Routes.vehicles);
        break;
      case 3:
        context.push(Routes.history);
        break;
    }
    // Reset to home after navigation
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) setState(() => _selectedNavIndex = 0);
    });
  }

  Future<void> _refreshData() async {
    await ref.read(routesProvider.notifier).loadRoutes();
    await ref.read(vehiclesProvider.notifier).loadVehicles();
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickActionCard(
            icon: Icons.add_road,
            label: 'Add Route',
            color: AppColors.primaryLight,
            onTap: () => context.push(Routes.addRoute),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickActionCard(
            icon: Icons.add,
            label: 'Add Vehicle',
            color: AppColors.secondary,
            onTap: () => context.push(Routes.addVehicle),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickActionCard(
            icon: Icons.compare_arrows,
            label: 'Compare',
            color: const Color(0xFF9C27B0),
            onTap: () => context.push(Routes.calculator),
          ),
        ),
      ],
    );
  }

  Widget _buildSummarySection(BuildContext context) {
    final routes = ref.watch(routesProvider);
    final vehicles = ref.watch(vehiclesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Commute Summary',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: InfoCard(
                icon: Icons.route,
                title: 'Routes',
                value: routes.routes.length.toString(),
                subtitle: routes.routes.isNotEmpty
                    ? 'Active routes'
                    : 'Add your first route',
                iconColor: AppColors.primaryLight,
                onTap: () => context.push(Routes.routes),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InfoCard(
                icon: Icons.directions_car,
                title: 'Vehicles',
                value: vehicles.vehicles.length.toString(),
                subtitle: vehicles.vehicles.isNotEmpty
                    ? 'Transport options'
                    : 'Add vehicles',
                iconColor: AppColors.secondary,
                onTap: () => context.push(Routes.vehicles),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentActivity(BuildContext context) {
    final routes = ref.watch(routesProvider);
    final vehicles = ref.watch(vehiclesProvider);

    if (routes.routes.isEmpty && vehicles.vehicles.isEmpty) {
      return CustomCard(
        child: Column(
          children: [
            const Icon(
              Icons.lightbulb_outline,
              size: 48,
              color: AppColors.warning,
            ),
            const SizedBox(height: 16),
            Text(
              'Get Started',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first route and vehicle to start comparing commute costs.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    text: 'Add Route',
                    onPressed: () => context.push(Routes.addRoute),
                    icon: Icons.add_road,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PrimaryButton(
                    text: 'Add Vehicle',
                    onPressed: () => context.push(Routes.addVehicle),
                    icon: Icons.add,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Quick Stats',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            TextButton(
              onPressed: () => context.push(Routes.history),
              child: const Text('View History'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildStatsChart(context),
      ],
    );
  }

  Widget _buildStatsChart(BuildContext context) {
    final theme = Theme.of(context);

    return CustomCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Monthly Cost Breakdown',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Compare your commute costs',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: [
                  PieChartSectionData(
                    value: 40,
                    title: 'Car',
                    color: AppColors.carColor,
                    radius: 60,
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  PieChartSectionData(
                    value: 30,
                    title: 'Metro',
                    color: AppColors.metroColor,
                    radius: 60,
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  PieChartSectionData(
                    value: 20,
                    title: 'Bike',
                    color: AppColors.bikeColor,
                    radius: 60,
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  PieChartSectionData(
                    value: 10,
                    title: 'Bus',
                    color: AppColors.busColor,
                    radius: 60,
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _ChartLegend(color: AppColors.carColor, label: 'Car'),
              _ChartLegend(color: AppColors.metroColor, label: 'Metro'),
              _ChartLegend(color: AppColors.bikeColor, label: 'Bike'),
              _ChartLegend(color: AppColors.busColor, label: 'Bus'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAiInsights(BuildContext context) {
    final isPro = _localStorage.isProUser();
    final remainingAi = 3 - _localStorage.getAiUsageToday();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'AI Insights',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (!isPro)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$remainingAi/3 left today',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.primaryLight,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        GradientCard(
          gradient: AppColors.primaryGradient,
          onTap: () => context.push(Routes.calculator),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.psychology,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Get Smart Recommendations',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Calculate your commute cost and get AI-powered savings tips.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white,
                size: 16,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Quick action card widget
class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Chart legend item
class _ChartLegend extends StatelessWidget {
  const _ChartLegend({
    required this.color,
    required this.label,
  });
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
