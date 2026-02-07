import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/custom_card.dart';
import '../../../../shared/widgets/state_widgets.dart';

/// Commute history entry model
class CommuteHistory {
  CommuteHistory({
    required this.id,
    required this.routeName,
    required this.vehicleName,
    required this.transportMode,
    required this.distanceKm,
    required this.cost,
    required this.date,
    required this.duration,
  });
  final String id;
  final String routeName;
  final String vehicleName;
  final TransportModeType transportMode;
  final double distanceKm;
  final double cost;
  final DateTime date;
  final Duration duration;
}

enum TransportModeType {
  car,
  motorcycle,
  bus,
  train,
  cycling,
  walking,
}

extension TransportModeTypeExt on TransportModeType {
  IconData get icon {
    switch (this) {
      case TransportModeType.car:
        return Icons.directions_car;
      case TransportModeType.motorcycle:
        return Icons.two_wheeler;
      case TransportModeType.bus:
        return Icons.directions_bus;
      case TransportModeType.train:
        return Icons.train;
      case TransportModeType.cycling:
        return Icons.directions_bike;
      case TransportModeType.walking:
        return Icons.directions_walk;
    }
  }

  Color get color {
    switch (this) {
      case TransportModeType.car:
        return Colors.blue;
      case TransportModeType.motorcycle:
        return Colors.orange;
      case TransportModeType.bus:
        return Colors.green;
      case TransportModeType.train:
        return Colors.purple;
      case TransportModeType.cycling:
        return Colors.teal;
      case TransportModeType.walking:
        return Colors.brown;
    }
  }
}

/// History provider
class HistoryNotifier extends StateNotifier<List<CommuteHistory>> {
  HistoryNotifier() : super([]);

  void addEntry(CommuteHistory entry) {
    state = [entry, ...state];
  }

  void clearHistory() {
    state = [];
  }

  double get totalCost => state.fold(0, (sum, e) => sum + e.cost);
  double get totalDistance => state.fold(0, (sum, e) => sum + e.distanceKm);
  int get totalTrips => state.length;
}

final historyProvider =
    StateNotifierProvider<HistoryNotifier, List<CommuteHistory>>(
  (ref) => HistoryNotifier(),
);

/// History page
class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyProvider);
    final notifier = ref.read(historyProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Commute History'),
        actions: [
          if (history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: () => _showClearDialog(context, ref),
              tooltip: 'Clear History',
            ),
        ],
      ),
      body: history.isEmpty
          ? const EmptyState(
              icon: Icons.history,
              title: 'No History Yet',
              message: 'Your commute trips will appear here as you log them.',
            )
          : ListView(
              padding: const EdgeInsets.all(AppConstants.screenPadding),
              children: [
                // Summary Card
                _SummaryCard(
                  totalTrips: notifier.totalTrips,
                  totalDistance: notifier.totalDistance,
                  totalCost: notifier.totalCost,
                ),
                const SizedBox(height: 24),

                Text(
                  'Recent Trips',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),

                ...history.map((entry) => _HistoryCard(entry: entry)),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showLogTripDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _showClearDialog(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear History?'),
        content: const Text('This will delete all your commute history.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      ref.read(historyProvider.notifier).clearHistory();
    }
  }

  void _showLogTripDialog(BuildContext context, WidgetRef ref) {
    // Demo: Add a sample entry
    ref.read(historyProvider.notifier).addEntry(
          CommuteHistory(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            routeName: 'Home to Office',
            vehicleName: 'My Car',
            transportMode: TransportModeType.car,
            distanceKm: 25,
            cost: 150,
            date: DateTime.now(),
            duration: const Duration(minutes: 45),
          ),
        );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Trip logged (Demo)')),
    );
  }
}

/// Summary card widget
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.totalTrips,
    required this.totalDistance,
    required this.totalCost,
  });
  final int totalTrips;
  final double totalDistance;
  final double totalCost;

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      backgroundColor: AppColors.primaryLight.withValues(alpha: 0.1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'This Month',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatItem(
                  icon: Icons.route,
                  value: '$totalTrips',
                  label: 'Trips',
                ),
              ),
              Expanded(
                child: _StatItem(
                  icon: Icons.straighten,
                  value: '${totalDistance.toStringAsFixed(0)} km',
                  label: 'Distance',
                ),
              ),
              Expanded(
                child: _StatItem(
                  icon: Icons.attach_money,
                  value: '₹${totalCost.toStringAsFixed(0)}',
                  label: 'Spent',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });
  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primaryLight),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// History card widget
class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.entry});
  final CommuteHistory entry;

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: entry.transportMode.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              entry.transportMode.icon,
              color: entry.transportMode.color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.routeName,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${entry.vehicleName} • ${entry.distanceKm.toStringAsFixed(1)} km',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  _formatDate(entry.date),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.color
                            ?.withValues(alpha: 0.7),
                      ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${entry.cost.toStringAsFixed(0)}',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text(
                _formatDuration(entry.duration),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final entryDate = DateTime(date.year, date.month, date.day);

    if (entryDate == today) {
      return 'Today ${_formatTime(date)}';
    } else if (entryDate == yesterday) {
      return 'Yesterday ${_formatTime(date)}';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  String _formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _formatDuration(Duration duration) {
    if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes % 60}m';
    }
    return '${duration.inMinutes}m';
  }
}
