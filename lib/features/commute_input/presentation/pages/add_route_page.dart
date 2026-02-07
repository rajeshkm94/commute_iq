import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/custom_textfield.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../providers/routes_provider.dart';

/// Add/Edit route page
class AddRoutePage extends ConsumerStatefulWidget {
  const AddRoutePage({super.key, this.routeId});
  final String? routeId;

  @override
  ConsumerState<AddRoutePage> createState() => _AddRoutePageState();
}

class _AddRoutePageState extends ConsumerState<AddRoutePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _distanceController = TextEditingController();
  final _startAddressController = TextEditingController();
  final _endAddressController = TextEditingController();

  String? _trafficLevel;
  bool _isLoading = false;
  bool get _isEditing => widget.routeId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _loadRoute();
    }
  }

  void _loadRoute() {
    final route =
        ref.read(routesProvider.notifier).getRouteById(widget.routeId!);
    if (route != null) {
      _nameController.text = route.name;
      _distanceController.text = route.distanceKm.toString();
      _startAddressController.text = route.startAddress ?? '';
      _endAddressController.text = route.endAddress ?? '';
      _trafficLevel = route.trafficLevel;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _distanceController.dispose();
    _startAddressController.dispose();
    _endAddressController.dispose();
    super.dispose();
  }

  Future<void> _saveRoute() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      bool success;

      if (_isEditing) {
        final existingRoute =
            ref.read(routesProvider.notifier).getRouteById(widget.routeId!);
        if (existingRoute != null) {
          success = await ref.read(routesProvider.notifier).updateRoute(
                existingRoute.copyWith(
                  name: _nameController.text.trim(),
                  distanceKm: double.parse(_distanceController.text),
                  startAddress: _startAddressController.text.trim().isNotEmpty
                      ? _startAddressController.text.trim()
                      : null,
                  endAddress: _endAddressController.text.trim().isNotEmpty
                      ? _endAddressController.text.trim()
                      : null,
                  trafficLevel: _trafficLevel,
                  updatedAt: DateTime.now(),
                ),
              );
        } else {
          success = false;
        }
      } else {
        success = await ref.read(routesProvider.notifier).addRoute(
              name: _nameController.text.trim(),
              distanceKm: double.parse(_distanceController.text),
              startAddress: _startAddressController.text.trim().isNotEmpty
                  ? _startAddressController.text.trim()
                  : null,
              endAddress: _endAddressController.text.trim().isNotEmpty
                  ? _endAddressController.text.trim()
                  : null,
              trafficLevel: _trafficLevel,
            );
      }

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing ? 'Route updated' : 'Route added'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Route' : 'Add Route'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.screenPadding),
          children: [
            // Route Name
            CustomTextField(
              controller: _nameController,
              label: 'Route Name',
              hint: 'e.g., Home to Office',
              prefixIcon: const Icon(Icons.route),
              validator: Validators.name,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),

            // Distance
            NumberTextField(
              controller: _distanceController,
              label: 'One-way Distance',
              hint: 'Enter distance in km',
              unit: 'km',
              prefixIcon: const Icon(Icons.straighten),
              validator: Validators.distance,
            ),
            const SizedBox(height: 8),
            Text(
              'Enter the one-way distance. Round-trip will be calculated automatically.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 24),

            // Start Address (Optional)
            CustomTextField(
              controller: _startAddressController,
              label: 'Start Address (Optional)',
              hint: 'e.g., 123 Home Street',
              prefixIcon: const Icon(Icons.my_location),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),

            // End Address (Optional)
            CustomTextField(
              controller: _endAddressController,
              label: 'End Address (Optional)',
              hint: 'e.g., Office Building, Main Road',
              prefixIcon: const Icon(Icons.location_on),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),

            // Traffic Level
            CustomDropdown<String>(
              label: 'Typical Traffic',
              hint: 'Select traffic level',
              value: _trafficLevel,
              prefixIcon: const Icon(Icons.traffic),
              items: const [
                DropdownMenuItem(
                    value: 'low', child: Text('Low - Usually free flowing',),),
                DropdownMenuItem(
                    value: 'medium', child: Text('Medium - Some congestion',),),
                DropdownMenuItem(
                    value: 'high', child: Text('High - Heavy traffic',),),
              ],
              onChanged: (value) => setState(() => _trafficLevel = value),
            ),
            const SizedBox(height: 32),

            // Save Button
            PrimaryButton(
              text: _isEditing ? 'Update Route' : 'Add Route',
              onPressed: _saveRoute,
              isLoading: _isLoading,
              icon: Icons.save,
            ),
          ],
        ),
      ),
    );
  }
}
