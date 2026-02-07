import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/injection_container.dart';
import '../../../../core/services/local_storage.dart';
import '../../../../shared/widgets/ad_widgets.dart';
import '../../../../shared/widgets/custom_card.dart';
import '../../../commute_input/domain/entities/commute_route.dart';
import '../../../commute_input/domain/entities/vehicle.dart';
import '../../ai/ai_service.dart';
import '../../logic/cost_calculator.dart';

/// Results page showing cost comparison
class ResultsPage extends ConsumerStatefulWidget {
  const ResultsPage({
    super.key,
    required this.route,
    required this.vehicles,
    required this.workDaysPerMonth,
    required this.includeRoundTrip,
  });
  final CommuteRoute route;
  final List<Vehicle> vehicles;
  final int workDaysPerMonth;
  final bool includeRoundTrip;

  @override
  ConsumerState<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends ConsumerState<ResultsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late List<CostResult> _results;
  late CostResult? _cheapestResult;
  String? _aiRecommendation;
  bool _isLoadingAI = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _calculateResults();
    _fetchAIRecommendation();
  }

  void _calculateResults() {
    final distanceKm = widget.includeRoundTrip
        ? widget.route.twoWayDistanceKm
        : widget.route.distanceKm;

    _results = widget.vehicles.map((vehicle) {
      final dailyCost = CostCalculator.calculateDailyCost(vehicle, distanceKm);
      final monthlyCost = CostCalculator.calculateMonthlyCost(
        vehicle,
        distanceKm,
        workDays: widget.workDaysPerMonth,
      );
      final yearlyCost = CostCalculator.calculateYearlyCost(
        vehicle,
        distanceKm,
        workDays: widget.workDaysPerMonth,
      );
      final co2 = CostCalculator.calculateCO2Emissions(vehicle, distanceKm);
      final calories =
          CostCalculator.calculateCaloriesBurnedStatic(vehicle, distanceKm);

      return CostResult(
        vehicle: vehicle,
        dailyCost: dailyCost,
        monthlyCost: monthlyCost,
        yearlyCost: yearlyCost,
        co2EmissionsKg: co2,
        caloriesBurned: calories,
      );
    }).toList();

    // Sort by monthly cost
    _results.sort((a, b) => a.monthlyCost.compareTo(b.monthlyCost));
    _cheapestResult = _results.isNotEmpty ? _results.first : null;
  }

  Future<void> _fetchAIRecommendation() async {
    final storage = getIt<LocalStorage>();
    final isPro = await storage.getIsPro();
    final remainingRequests = await storage.getAIRequestsRemaining();

    if (!isPro && remainingRequests <= 0) {
      setState(() {
        _aiRecommendation = 'Upgrade to Pro for unlimited AI recommendations';
      });
      return;
    }

    setState(() => _isLoadingAI = true);

    try {
      final aiService = getIt<AiService>();
      final recommendation = await aiService.getRecommendation(
        route: widget.route,
        vehicles: widget.vehicles,
        results: _results,
      );

      if (!isPro) {
        await storage.decrementAIRequests();
      }

      setState(() {
        _aiRecommendation = recommendation;
        _isLoadingAI = false;
      });
    } catch (e) {
      setState(() {
        _aiRecommendation = 'Unable to get AI recommendation. $e';
        _isLoadingAI = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPro = ref.watch(isProProvider).value ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Results'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareResults,
            tooltip: 'Share',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Costs'),
            Tab(text: 'Chart'),
            Tab(text: 'Details'),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildCostsTab(),
                _buildChartTab(),
                _buildDetailsTab(),
              ],
            ),
          ),
          if (!isPro)
            const SafeArea(
              child: AdContainer(height: 60),
            ),
        ],
      ),
    );
  }

  Widget _buildCostsTab() {
    return ListView(
      padding: const EdgeInsets.all(AppConstants.screenPadding),
      children: [
        // Route info
        CustomCard(
          child: Row(
            children: [
              const Icon(Icons.route, color: AppColors.primaryLight),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.route.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Text(
                      '${widget.includeRoundTrip ? widget.route.twoWayDistanceKm : widget.route.distanceKm} km × ${widget.workDaysPerMonth} days/month',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Winner card
        if (_cheapestResult != null) _WinnerCard(result: _cheapestResult!),
        const SizedBox(height: 16),

        // All results
        Text(
          'All Options',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        ...List.generate(_results.length, (index) {
          final result = _results[index];
          final isWinner = result == _cheapestResult;
          return _ResultCard(
            result: result,
            rank: index + 1,
            isWinner: isWinner,
          );
        }),
        const SizedBox(height: 24),

        // AI Recommendation
        _buildAIRecommendation(),
      ],
    );
  }

  Widget _buildChartTab() {
    if (_results.isEmpty) {
      return const Center(child: Text('No data to display'));
    }

    return Padding(
      padding: const EdgeInsets.all(AppConstants.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Monthly Cost Comparison',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: _results
                        .map((r) => r.monthlyCost)
                        .reduce((a, b) => a > b ? a : b) *
                    1.2,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final result = _results[group.x];
                      return BarTooltipItem(
                        '${result.vehicle.name}\n₹${result.monthlyCost.toStringAsFixed(0)}/month',
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() >= _results.length) {
                          return const SizedBox();
                        }
                        final result = _results[value.toInt()];
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Icon(result.vehicle.mode.icon, size: 20),
                        );
                      },
                      reservedSize: 40,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 60,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '₹${value.toInt()}',
                          style: Theme.of(context).textTheme.bodySmall,
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(_results.length, (index) {
                  final result = _results[index];
                  final isWinner = result == _cheapestResult;
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: result.monthlyCost,
                        color: isWinner
                            ? AppColors.secondary
                            : result.vehicle.mode.color,
                        width: 40,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),),
                      ),
                    ],
                  );
                },),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Legend
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: _results.map((result) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: result == _cheapestResult
                          ? AppColors.secondary
                          : result.vehicle.mode.color,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    result.vehicle.name,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsTab() {
    return ListView(
      padding: const EdgeInsets.all(AppConstants.screenPadding),
      children: _results.map((result) {
        return _DetailCard(result: result);
      }).toList(),
    );
  }

  Widget _buildAIRecommendation() {
    return CustomCard(
      backgroundColor: AppColors.primaryLight.withValues(alpha: 0.05),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.auto_awesome,
                    color: AppColors.primaryLight,),
              ),
              const SizedBox(width: 12),
              Text(
                'AI Recommendation',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_isLoadingAI)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            )
          else
            Text(
              _aiRecommendation ?? 'No recommendation available',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
        ],
      ),
    );
  }

  void _shareResults() {
    // FEATURE: Implement share functionality using ExportService
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Share feature coming soon!')),
    );
  }
}

/// Cost result model
class CostResult {
  CostResult({
    required this.vehicle,
    required this.dailyCost,
    required this.monthlyCost,
    required this.yearlyCost,
    required this.co2EmissionsKg,
    required this.caloriesBurned,
  });
  final Vehicle vehicle;
  final double dailyCost;
  final double monthlyCost;
  final double yearlyCost;
  final double co2EmissionsKg;
  final double caloriesBurned;

  double get savingsVsMax => 0; // Will be calculated when comparing
}

/// Winner card widget
class _WinnerCard extends StatelessWidget {
  const _WinnerCard({required this.result});
  final CostResult result;

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      backgroundColor: AppColors.secondary.withValues(alpha: 0.1),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emoji_events,
                  color: AppColors.secondary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Best Option',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      result.vehicle.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),
              Icon(
                result.vehicle.mode.icon,
                size: 32,
                color: result.vehicle.mode.color,
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _CostColumn(
                label: 'Daily',
                value: '₹${result.dailyCost.toStringAsFixed(0)}',
              ),
              _CostColumn(
                label: 'Monthly',
                value: '₹${result.monthlyCost.toStringAsFixed(0)}',
                isHighlighted: true,
              ),
              _CostColumn(
                label: 'Yearly',
                value: '₹${result.yearlyCost.toStringAsFixed(0)}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CostColumn extends StatelessWidget {
  const _CostColumn({
    required this.label,
    required this.value,
    this.isHighlighted = false,
  });
  final String label;
  final String value;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isHighlighted ? AppColors.secondary : null,
              ),
        ),
      ],
    );
  }
}

/// Result card widget
class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.result,
    required this.rank,
    this.isWinner = false,
  });
  final CostResult result;
  final int rank;
  final bool isWinner;

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isWinner
                  ? AppColors.secondary
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '#$rank',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isWinner ? Colors.white : null,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            result.vehicle.mode.icon,
            color: result.vehicle.mode.color,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.vehicle.name,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                Text(
                  result.vehicle.mode.displayName,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${result.monthlyCost.toStringAsFixed(0)}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isWinner ? AppColors.secondary : null,
                    ),
              ),
              Text(
                '/month',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Detail card widget
class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.result});
  final CostResult result;

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                result.vehicle.mode.icon,
                color: result.vehicle.mode.color,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  result.vehicle.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          _DetailRow(
              label: 'Daily Cost',
              value: '₹${result.dailyCost.toStringAsFixed(2)}',),
          _DetailRow(
              label: 'Monthly Cost',
              value: '₹${result.monthlyCost.toStringAsFixed(2)}',),
          _DetailRow(
              label: 'Yearly Cost',
              value: '₹${result.yearlyCost.toStringAsFixed(2)}',),
          const Divider(height: 24),
          _DetailRow(
            label: 'CO₂ Emissions',
            value: '${result.co2EmissionsKg.toStringAsFixed(2)} kg/day',
            icon: Icons.eco,
            iconColor: AppColors.ecoFriendly,
          ),
          _DetailRow(
            label: 'Calories Burned',
            value: '${result.caloriesBurned.toStringAsFixed(0)} kcal/day',
            icon: Icons.local_fire_department,
            iconColor: Colors.orange,
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.icon,
    this.iconColor,
  });
  final String label;
  final String value;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: iconColor),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

/// Provider for checking pro status
final isProProvider = FutureProvider<bool>((ref) async {
  final storage = getIt<LocalStorage>();
  return storage.getIsPro();
});
