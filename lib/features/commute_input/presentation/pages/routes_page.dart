import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/custom_card.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/state_widgets.dart';
import '../../domain/entities/commute_route.dart';
import '../providers/routes_provider.dart';

/// Routes list page
class RoutesPage extends ConsumerWidget {
  const RoutesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routesState = ref.watch(routesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Routes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push(Routes.addRoute),
            tooltip: 'Add Route',
          ),
        ],
      ),
      body: _buildBody(context, ref, routesState),
      floatingActionButton: routesState.routes.isNotEmpty
          ? FloatingActionButton(
              onPressed: () => context.push(Routes.addRoute),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, RoutesState state) {
    if (state.isLoading) {
      return const LoadingState(message: 'Loading routes...');
    }

    if (state.error != null) {
      return ErrorState(
        title: 'Failed to load routes',
        message: state.error,
        onRetry: () => ref.read(routesProvider.notifier).loadRoutes(),
      );
    }

    if (state.routes.isEmpty) {
      return EmptyState(
        icon: Icons.route,
        title: 'No Routes Yet',
        message: 'Add your first commute route to start calculating costs.',
        action: PrimaryButton(
          text: 'Add Route',
          onPressed: () => context.push(Routes.addRoute),
          icon: Icons.add,
          width: 200,
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: state.routes.length,
      itemBuilder: (context, index) {
        final route = state.routes[index];
        return _RouteCard(
          route: route,
          onTap: () => context.push('/routes/edit/${route.id}'),
          onSetDefault: () {
            ref.read(routesProvider.notifier).setDefaultRoute(route.id);
          },
          onDelete: () => _showDeleteDialog(context, ref, route),
        );
      },
    );
  }

  Future<void> _showDeleteDialog(
    BuildContext context,
    WidgetRef ref,
    CommuteRoute route,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Route'),
        content: Text('Are you sure you want to delete "${route.name}"?'),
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
      await ref.read(routesProvider.notifier).deleteRoute(route.id);
    }
  }
}

/// Route card widget
class _RouteCard extends StatelessWidget {
  const _RouteCard({
    required this.route,
    required this.onTap,
    required this.onSetDefault,
    required this.onDelete,
  });
  final CommuteRoute route;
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
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.route,
                  color: AppColors.primaryLight,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          route.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (route.isDefault) ...[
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
                      '${route.distanceKm.toStringAsFixed(1)} km one-way • ${route.twoWayDistanceKm.toStringAsFixed(1)} km round trip',
                      style: theme.textTheme.bodySmall,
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
                  if (!route.isDefault)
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
          if (route.startAddress != null || route.endAddress != null) ...[
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            if (route.startAddress != null)
              Row(
                children: [
                  const Icon(Icons.my_location,
                      size: 16, color: AppColors.secondary,),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      route.startAddress!,
                      style: theme.textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            if (route.startAddress != null && route.endAddress != null)
              const SizedBox(height: 4),
            if (route.endAddress != null)
              Row(
                children: [
                  const Icon(Icons.location_on,
                      size: 16, color: AppColors.error,),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      route.endAddress!,
                      style: theme.textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}
