import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/custom_card.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/state_widgets.dart';
import '../../domain/entities/vehicle.dart';
import '../providers/vehicles_provider.dart';

/// Vehicles list page
class VehiclesPage extends ConsumerWidget {
  const VehiclesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehiclesState = ref.watch(vehiclesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Vehicles'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push(Routes.addVehicle),
            tooltip: 'Add Vehicle',
          ),
        ],
      ),
      body: _buildBody(context, ref, vehiclesState),
      floatingActionButton: vehiclesState.vehicles.isNotEmpty
          ? FloatingActionButton(
              onPressed: () => context.push(Routes.addVehicle),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, VehiclesState state) {
    if (state.isLoading) {
      return const LoadingState(message: 'Loading vehicles...');
    }

    if (state.error != null) {
      return ErrorState(
        title: 'Failed to load vehicles',
        message: state.error,
        onRetry: () => ref.read(vehiclesProvider.notifier).loadVehicles(),
      );
    }

    if (state.vehicles.isEmpty) {
      return EmptyState(
        icon: Icons.directions_car,
        title: 'No Vehicles Yet',
        message: 'Add your first vehicle to start calculating commute costs.',
        action: PrimaryButton(
          text: 'Add Vehicle',
          onPressed: () => context.push(Routes.addVehicle),
          icon: Icons.add,
          width: 200,
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: state.vehicles.length,
      itemBuilder: (context, index) {
        final vehicle = state.vehicles[index];
        return _VehicleCard(
          vehicle: vehicle,
          onTap: () => context.push('/vehicles/edit/${vehicle.id}'),
          onSetDefault: () {
            ref.read(vehiclesProvider.notifier).setDefaultVehicle(vehicle.id);
          },
          onDelete: () => _showDeleteDialog(context, ref, vehicle),
        );
      },
    );
  }

  Future<void> _showDeleteDialog(
    BuildContext context,
    WidgetRef ref,
    Vehicle vehicle,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Vehicle'),
        content: Text('Are you sure you want to delete "${vehicle.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      await ref.read(vehiclesProvider.notifier).deleteVehicle(vehicle.id);
    }
  }
}

/// Vehicle card widget
class _VehicleCard extends StatelessWidget {
  const _VehicleCard({
    required this.vehicle,
    required this.onTap,
    required this.onSetDefault,
    required this.onDelete,
  });
  final Vehicle vehicle;
  final VoidCallback onTap;
  final VoidCallback onSetDefault;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CustomCard(
      margin: const EdgeInsets.only(bottom: 12),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: vehicle.mode.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  vehicle.mode.icon,
                  color: vehicle.mode.color,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            vehicle.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (vehicle.isDefault) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Default',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.secondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      vehicle.mode.displayName,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: vehicle.mode.color,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'default':
                      onSetDefault();
                      break;
                    case 'delete':
                      onDelete();
                      break;
                  }
                },
                itemBuilder: (context) => [
                  if (!vehicle.isDefault)
                    const PopupMenuItem(
                      value: 'default',
                      child: Row(
                        children: [
                          Icon(Icons.check_circle_outline, size: 20),
                          SizedBox(width: 8),
                          Text('Set as Default'),
                        ],
                      ),
                    ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline,
                            size: 20, color: AppColors.error,),
                        SizedBox(width: 8),
                        Text('Delete',
                            style: TextStyle(color: AppColors.error,),),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 8),
          _buildDetails(theme),
        ],
      ),
    );
  }

  Widget _buildDetails(ThemeData theme) {
    final details = <Widget>[
      // Fuel type for motorized vehicles
      _DetailChip(
        icon: Icons.local_gas_station,
        label: vehicle.fuelType.displayName,
      ),
    ];

    // Fuel efficiency
    if (vehicle.efficiencyKmPerL != null) {
      details.add(
        _DetailChip(
          icon: Icons.speed,
          label: '${vehicle.efficiencyKmPerL!.toStringAsFixed(1)} km/L',
        ),
      );
    }

    // Electric efficiency (note: entity uses kWh per km, not km per kWh)
    if (vehicle.efficiencyKwhPerKm != null) {
      details.add(
        _DetailChip(
          icon: Icons.bolt,
          label:
              '${(1 / vehicle.efficiencyKwhPerKm!).toStringAsFixed(1)} km/kWh',
        ),
      );
    }

    // Fare per km for public transport
    if (vehicle.perKmRate != null) {
      details.add(
        _DetailChip(
          icon: Icons.attach_money,
          label: '${vehicle.perKmRate!.toStringAsFixed(2)}/km',
        ),
      );
    }

    // Base fare
    if (vehicle.baseFare != null) {
      details.add(
        _DetailChip(
          icon: Icons.flag,
          label: 'Base: ${vehicle.baseFare!.toStringAsFixed(2)}',
        ),
      );
    }

    // Ticket price (monthly pass equivalent)
    if (vehicle.ticketPrice != null) {
      details.add(
        _DetailChip(
          icon: Icons.credit_card,
          label: 'Ticket: ${vehicle.ticketPrice!.toStringAsFixed(0)}',
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: details,
    );
  }
}

class _DetailChip extends StatelessWidget {
  const _DetailChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.textTheme.bodySmall?.color),
          const SizedBox(width: 4),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
