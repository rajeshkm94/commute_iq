import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/injection_container.dart';
import '../../../../core/services/local_storage.dart';
import '../../../../shared/widgets/custom_card.dart';

/// Settings page
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _isDarkMode = false;
  bool _isPro = false;
  String _currency = 'INR';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final storage = getIt<LocalStorage>();
    final isDark = storage.getThemeMode() == 'dark';
    final isPro = await storage.getIsPro();

    setState(() {
      _isDarkMode = isDark;
      _isPro = isPro;
    });
  }

  Future<void> _toggleTheme(bool isDark) async {
    final storage = getIt<LocalStorage>();
    await storage.setThemeMode(isDark ? 'dark' : 'light');
    setState(() => _isDarkMode = isDark);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        children: [
          // Pro Status Card
          if (!_isPro) _buildProCard(),
          if (!_isPro) const SizedBox(height: 24),

          // Appearance Section
          _buildSectionHeader('Appearance'),
          CustomCard(
            child: Column(
              children: [
                _SettingsTile(
                  icon: Icons.dark_mode,
                  title: 'Dark Mode',
                  subtitle: 'Use dark theme',
                  trailing: Switch(
                    value: _isDarkMode,
                    onChanged: _toggleTheme,
                  ),
                ),
                const Divider(),
                _SettingsTile(
                  icon: Icons.language,
                  title: 'Language',
                  subtitle: 'English',
                  onTap: () => context.push(Routes.language),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Preferences Section
          _buildSectionHeader('Preferences'),
          CustomCard(
            child: Column(
              children: [
                _SettingsTile(
                  icon: Icons.attach_money,
                  title: 'Currency',
                  subtitle: _currency,
                  onTap: _showCurrencyPicker,
                ),
                const Divider(),
                _SettingsTile(
                  icon: Icons.calendar_today,
                  title: 'Default Work Days',
                  subtitle:
                      '${AppConstants.defaultWorkDaysPerMonth} days/month',
                  onTap: _showWorkDaysPicker,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Safety Section
          _buildSectionHeader('Safety'),
          CustomCard(
            child: Column(
              children: [
                _SettingsTile(
                  icon: Icons.emergency,
                  iconColor: AppColors.error,
                  title: 'Emergency Contacts',
                  subtitle: 'Manage SOS contacts',
                  onTap: () => context.push(Routes.emergencyContacts),
                ),
                const Divider(),
                _SettingsTile(
                  icon: Icons.car_crash,
                  iconColor: AppColors.warning,
                  title: 'Crash Detection',
                  subtitle: 'Auto-detect accidents',
                  trailing: Switch(
                    value: true,
                    onChanged: (value) {
                      // TODO: Implement crash detection toggle
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Data Section
          _buildSectionHeader('Data'),
          CustomCard(
            child: Column(
              children: [
                _SettingsTile(
                  icon: Icons.history,
                  title: 'Commute History',
                  subtitle: 'View past trips',
                  onTap: () => context.push(Routes.history),
                ),
                const Divider(),
                _SettingsTile(
                  icon: Icons.cloud_upload,
                  title: 'Backup & Sync',
                  subtitle: 'Sync data to cloud',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Coming soon!')),
                    );
                  },
                ),
                const Divider(),
                _SettingsTile(
                  icon: Icons.delete_sweep,
                  iconColor: AppColors.error,
                  title: 'Clear All Data',
                  subtitle: 'Delete all routes and vehicles',
                  onTap: _showClearDataDialog,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // About Section
          _buildSectionHeader('About'),
          CustomCard(
            child: Column(
              children: [
                _SettingsTile(
                  icon: Icons.info,
                  title: 'About CommuteIQ',
                  subtitle: 'Version 1.0.0',
                  onTap: _showAboutDialog,
                ),
                const Divider(),
                _SettingsTile(
                  icon: Icons.privacy_tip,
                  title: 'Privacy Policy',
                  onTap: () {
                    // TODO: Open privacy policy
                  },
                ),
                const Divider(),
                _SettingsTile(
                  icon: Icons.description,
                  title: 'Terms of Service',
                  onTap: () {
                    // TODO: Open terms
                  },
                ),
                const Divider(),
                _SettingsTile(
                  icon: Icons.star_rate,
                  title: 'Rate the App',
                  onTap: () {
                    // TODO: Open app store
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildProCard() {
    return CustomCard(
      backgroundColor: AppColors.primaryLight.withValues(alpha: 0.1),
      onTap: () => context.push(Routes.proUpgrade),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.workspace_premium,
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
                  'Upgrade to Pro',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Unlimited AI, no ads, advanced features',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }

  void _showCurrencyPicker() {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Select Currency',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Indian Rupee (₹)'),
              trailing: _currency == 'INR' ? const Icon(Icons.check) : null,
              onTap: () {
                setState(() => _currency = 'INR');
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('US Dollar (\$)'),
              trailing: _currency == 'USD' ? const Icon(Icons.check) : null,
              onTap: () {
                setState(() => _currency = 'USD');
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Euro (€)'),
              trailing: _currency == 'EUR' ? const Icon(Icons.check) : null,
              onTap: () {
                setState(() => _currency = 'EUR');
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showWorkDaysPicker() {
    // TODO: Implement work days picker
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Work days picker coming soon!')),
    );
  }

  Future<void> _showClearDataDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data?'),
        content: const Text(
          'This will permanently delete all your routes, vehicles, and commute history. This action cannot be undone.',
        ),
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
      // TODO: Clear all data
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All data cleared')),
        );
      }
    }
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'CommuteIQ',
      applicationVersion: '1.0.0',
      applicationIcon: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.commute, color: Colors.white),
      ),
      children: [
        const Text(
          'AI-powered commute cost analyzer and predictor. '
          'Calculate costs, compare transport modes, and get personalized recommendations.',
        ),
      ],
    );
  }
}

/// Settings tile widget
class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    this.iconColor,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });
  final IconData icon;
  final Color? iconColor;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: iconColor),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing:
          trailing ?? (onTap != null ? const Icon(Icons.chevron_right) : null),
      onTap: onTap,
    );
  }
}
