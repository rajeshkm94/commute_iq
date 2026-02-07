import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/custom_card.dart';

/// Pro upgrade page
class ProUpgradePage extends ConsumerWidget {
  const ProUpgradePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.workspace_premium,
                        size: 48,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'CommuteIQ Pro',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Unlock Premium Features',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Get the most out of CommuteIQ with Pro',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),

                  // Features
                  const _FeatureCard(
                    icon: Icons.auto_awesome,
                    title: 'Unlimited AI Recommendations',
                    description: 'Get personalized commute advice anytime',
                    color: AppColors.secondary,
                  ),
                  const _FeatureCard(
                    icon: Icons.block,
                    title: 'Ad-Free Experience',
                    description: 'No interruptions, pure productivity',
                    color: AppColors.error,
                  ),
                  const _FeatureCard(
                    icon: Icons.route,
                    title: 'Unlimited Routes & Vehicles',
                    description: 'Save as many as you need',
                    color: AppColors.primaryLight,
                  ),
                  const _FeatureCard(
                    icon: Icons.analytics,
                    title: 'Advanced Analytics',
                    description: 'Detailed cost breakdowns and trends',
                    color: Colors.purple,
                  ),
                  const _FeatureCard(
                    icon: Icons.cloud_sync,
                    title: 'Cloud Backup & Sync',
                    description: 'Access your data anywhere',
                    color: Colors.blue,
                  ),
                  const _FeatureCard(
                    icon: Icons.support_agent,
                    title: 'Priority Support',
                    description: 'Get help when you need it',
                    color: Colors.teal,
                  ),
                  const SizedBox(height: 32),

                  // Pricing
                  _buildPricingSection(context),
                  const SizedBox(height: 32),

                  // Terms
                  Center(
                    child: Text(
                      'Cancel anytime. Terms apply.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPricingSection(BuildContext context) {
    return Column(
      children: [
        // Monthly Plan
        _PricingCard(
          title: 'Monthly',
          price: '₹99',
          period: '/month',
          isPopular: false,
          onTap: () => _subscribe(context, 'monthly'),
        ),
        const SizedBox(height: 12),

        // Yearly Plan
        _PricingCard(
          title: 'Yearly',
          price: '₹799',
          period: '/year',
          savings: 'Save 33%',
          isPopular: true,
          onTap: () => _subscribe(context, 'yearly'),
        ),
        const SizedBox(height: 12),

        // Lifetime Plan
        _PricingCard(
          title: 'Lifetime',
          price: '₹1,999',
          period: 'one-time',
          savings: 'Best Value',
          isPopular: false,
          onTap: () => _subscribe(context, 'lifetime'),
        ),
      ],
    );
  }

  void _subscribe(BuildContext context, String plan) {
    // TODO: Implement in-app purchase
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Subscribing to $plan plan... (Demo)')),
    );
  }
}

/// Feature card widget
class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const Icon(Icons.check_circle, color: AppColors.secondary, size: 20),
        ],
      ),
    );
  }
}

/// Pricing card widget
class _PricingCard extends StatelessWidget {
  const _PricingCard({
    required this.title,
    required this.price,
    required this.period,
    this.savings,
    required this.isPopular,
    required this.onTap,
  });
  final String title;
  final String price;
  final String period;
  final String? savings;
  final bool isPopular;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CustomCard(
          onTap: onTap,
          backgroundColor:
              isPopular ? AppColors.primaryLight.withValues(alpha: 0.1) : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      if (savings != null)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            savings!,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppColors.secondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                          ),
                        ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      price,
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    Text(
                      period,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (isPopular)
          Positioned(
            top: 0,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: const BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
              child: Text(
                'POPULAR',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
              ),
            ),
          ),
      ],
    );
  }
}
