import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/custom_card.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/state_widgets.dart';
import '../../../commute_input/domain/entities/commute_route.dart';
import '../../../commute_input/domain/entities/vehicle.dart';
import '../../../commute_input/presentation/providers/routes_provider.dart';
import '../../../commute_input/presentation/providers/vehicles_provider.dart';

/// Calculator page for selecting route and vehicles to compare
class CalculatorPage extends ConsumerStatefulWidget {
  const CalculatorPage({super.key});

  @override
  ConsumerState<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends ConsumerState<CalculatorPage> {
  CommuteRoute? _selectedRoute;
  final List<Vehicle> _selectedVehicles = [];
  int _workDaysPerMonth = AppConstants.defaultWorkDaysPerMonth;
  bool _includeRoundTrip = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _setDefaults());
  }

  void _setDefaults() {
    final routesState = ref.read(routesProvider);
    final vehiclesState = ref.read(vehiclesProvider);

    setState(() {
      // Set default route
      _selectedRoute = routesState.routes.firstWhere(
        (r) => r.isDefault,
        orElse: () => routesState.routes.isNotEmpty
            ? routesState.routes.first
            : CommuteRoute.empty(),
      );
      if (_selectedRoute?.id.isEmpty ?? false) _selectedRoute = null;

      // Set default vehicle
      final defaultVehicle = vehiclesState.vehicles.firstWhere(
        (v) => v.isDefault,
        orElse: () => vehiclesState.vehicles.isNotEmpty
            ? vehiclesState.vehicles.first
            : Vehicle.empty(),
      );
      if (defaultVehicle.id.isNotEmpty) {
        _selectedVehicles.add(defaultVehicle);
      }
    });
  }

  void _toggleVehicle(Vehicle vehicle) {
    setState(() {
      if (_selectedVehicles.any((v) => v.id == vehicle.id)) {
        _selectedVehicles.removeWhere((v) => v.id == vehicle.id);
      } else {
        if (_selectedVehicles.length < AppConstants.maxVehiclesToCompare) {
          _selectedVehicles.add(vehicle);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Maximum ${AppConstants.maxVehiclesToCompare} vehicles for comparison',),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    });
  }

  void _calculate() {
    if (_selectedRoute == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a route'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedVehicles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one vehicle'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    context.push(
      Routes.results,
      extra: {
        'route': _selectedRoute,
        'vehicles': _selectedVehicles,
        'workDaysPerMonth': _workDaysPerMonth,
        'includeRoundTrip': _includeRoundTrip,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final routesState = ref.watch(routesProvider);
    final vehiclesState = ref.watch(vehiclesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculate Costs'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        children: [
          // Route Selection
          _buildRouteSection(routesState),
          const SizedBox(height: 24),

          // Vehicle Selection
          _buildVehicleSection(vehiclesState),
          const SizedBox(height: 24),

          // Options
          _buildOptionsSection(),
          const SizedBox(height: 32),

          // Calculate Button
          PrimaryButton(
            text: 'Calculate & Compare',
            onPressed: _calculate,
            icon: Icons.calculate,
          ),
        ],
      ),
    );
  }

  Widget _buildRouteSection(RoutesState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Select Route',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            TextButton.icon(
              onPressed: () => context.push(Routes.addRoute),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (state.routes.isEmpty)
          EmptyState(
            icon: Icons.route,
            title: 'No Routes',
            message: 'Add a route to get started',
            compact: true,
            action: PrimaryButton(
              text: 'Add Route',
              onPressed: () => context.push(Routes.addRoute),
              icon: Icons.add,
              isOutlined: true,
              height: 40,
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: state.routes.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final route = state.routes[index];
              final isSelected = _selectedRoute?.id == route.id;
              return _SelectableCard(
                isSelected: isSelected,
                onTap: () => setState(() => _selectedRoute = route),
                child: Row(
                  children: [
                    Icon(
                      Icons.route,
                      color: isSelected ? AppColors.primaryLight : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            route.name,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          Text(
                            '${route.distanceKm.toStringAsFixed(1)} km one-way',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      const Icon(Icons.check_circle,
                          color: AppColors.primaryLight,),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildVehicleSection(VehiclesState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Select Vehicles (${_selectedVehicles.length}/${AppConstants.maxVehiclesToCompare})',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            TextButton.icon(
              onPressed: () => context.push(Routes.addVehicle),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Select multiple vehicles to compare costs',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        if (state.vehicles.isEmpty)
          EmptyState(
            icon: Icons.directions_car,
            title: 'No Vehicles',
            message: 'Add a vehicle to compare costs',
            compact: true,
            action: PrimaryButton(
              text: 'Add Vehicle',
              onPressed: () => context.push(Routes.addVehicle),
              icon: Icons.add,
              isOutlined: true,
              height: 40,
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.5,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: state.vehicles.length,
            itemBuilder: (context, index) {
              final vehicle = state.vehicles[index];
              final isSelected =
                  _selectedVehicles.any((v) => v.id == vehicle.id);
              return _SelectableCard(
                isSelected: isSelected,
                onTap: () => _toggleVehicle(vehicle),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      vehicle.mode.icon,
                      size: 28,
                      color: isSelected ? vehicle.mode.color : null,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      vehicle.name,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      vehicle.mode.displayName,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: vehicle.mode.color,
                            fontSize: 10,
                          ),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildOptionsSection() {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Options',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Work Days per Month',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              SizedBox(
                width: 120,
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _workDaysPerMonth > 1
                          ? () => setState(() => _workDaysPerMonth--)
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Expanded(
                      child: Text(
                        '$_workDaysPerMonth',
                        textAlign: TextAlign.center,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                    ),
                    IconButton(
                      onPressed: _workDaysPerMonth < 31
                          ? () => setState(() => _workDaysPerMonth++)
                          : null,
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Include Round Trip'),
            subtitle: const Text('Calculate for both ways'),
            value: _includeRoundTrip,
            onChanged: (value) => setState(() => _includeRoundTrip = value),
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}

/// Selectable card widget
class _SelectableCard extends StatelessWidget {
  const _SelectableCard({
    required this.isSelected,
    required this.onTap,
    required this.child,
  });
  final bool isSelected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryLight.withValues(alpha: 0.1)
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primaryLight : Colors.transparent,
            width: 2,
          ),
        ),
        child: child,
      ),
    );
  }
}
