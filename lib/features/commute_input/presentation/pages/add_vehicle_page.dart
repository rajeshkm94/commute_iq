import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/custom_textfield.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../domain/entities/vehicle.dart';
import '../providers/vehicles_provider.dart';

/// Add/Edit vehicle page
class AddVehiclePage extends ConsumerStatefulWidget {
  const AddVehiclePage({super.key, this.vehicleId});
  final String? vehicleId;

  @override
  ConsumerState<AddVehiclePage> createState() => _AddVehiclePageState();
}

class _AddVehiclePageState extends ConsumerState<AddVehiclePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _fuelEfficiencyController = TextEditingController();
  final _fuelPriceController = TextEditingController();
  final _electricEfficiencyController = TextEditingController();
  final _electricityPriceController = TextEditingController();
  final _farePerKmController = TextEditingController();
  final _baseFareController = TextEditingController();
  final _monthlyPassController = TextEditingController();
  final _maintenanceCostController = TextEditingController();
  final _insuranceCostController = TextEditingController();
  final _parkingCostController = TextEditingController();
  final _tollCostController = TextEditingController();

  TransportMode? _selectedMode;
  FuelType? _selectedFuelType;
  bool _isLoading = false;
  bool get _isEditing => widget.vehicleId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadVehicle());
    }
  }

  void _loadVehicle() {
    final vehicle =
        ref.read(vehiclesProvider.notifier).getVehicleById(widget.vehicleId!);
    if (vehicle != null) {
      _nameController.text = vehicle.name;
      _selectedMode = vehicle.mode;
      _selectedFuelType = vehicle.fuelType;

      if (vehicle.efficiencyKmPerL != null) {
        _fuelEfficiencyController.text = vehicle.efficiencyKmPerL.toString();
      }
      if (vehicle.fuelPricePerUnit != null) {
        _fuelPriceController.text = vehicle.fuelPricePerUnit.toString();
      }
      if (vehicle.efficiencyKwhPerKm != null) {
        _electricEfficiencyController.text =
            (1 / vehicle.efficiencyKwhPerKm!).toString();
      }
      if (vehicle.fuelPricePerUnit != null &&
          vehicle.fuelType == FuelType.electric) {
        _electricityPriceController.text = vehicle.fuelPricePerUnit.toString();
      }
      if (vehicle.perKmRate != null) {
        _farePerKmController.text = vehicle.perKmRate.toString();
      }
      if (vehicle.baseFare != null) {
        _baseFareController.text = vehicle.baseFare.toString();
      }
      if (vehicle.ticketPrice != null) {
        _monthlyPassController.text = vehicle.ticketPrice.toString();
      }
      // parkingCostDaily and tollCostDaily are non-nullable with defaults
      _parkingCostController.text = vehicle.parkingCostDaily.toString();
      _tollCostController.text = vehicle.tollCostDaily.toString();
      setState(() {});
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _fuelEfficiencyController.dispose();
    _fuelPriceController.dispose();
    _electricEfficiencyController.dispose();
    _electricityPriceController.dispose();
    _farePerKmController.dispose();
    _baseFareController.dispose();
    _monthlyPassController.dispose();
    _maintenanceCostController.dispose();
    _insuranceCostController.dispose();
    _parkingCostController.dispose();
    _tollCostController.dispose();
    super.dispose();
  }

  double? _parseDouble(TextEditingController controller) {
    final text = controller.text.trim();
    return text.isEmpty ? null : double.tryParse(text);
  }

  Future<void> _saveVehicle() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a transport mode'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      bool success;
      if (_isEditing) {
        final vehicle = Vehicle(
          id: widget.vehicleId!,
          name: _nameController.text.trim(),
          mode: _selectedMode!,
          fuelType: _selectedFuelType ?? FuelType.none,
          efficiencyKmPerL: _parseDouble(_fuelEfficiencyController),
          fuelPricePerUnit: _parseDouble(_fuelPriceController) ??
              _parseDouble(_electricityPriceController),
          efficiencyKwhPerKm:
              _parseDouble(_electricEfficiencyController) != null
                  ? 1 / _parseDouble(_electricEfficiencyController)!
                  : null,
          perKmRate: _parseDouble(_farePerKmController),
          baseFare: _parseDouble(_baseFareController),
          ticketPrice: _parseDouble(_monthlyPassController),
          parkingCostDaily: _parseDouble(_parkingCostController) ?? 0,
          tollCostDaily: _parseDouble(_tollCostController) ?? 0,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        success =
            await ref.read(vehiclesProvider.notifier).updateVehicle(vehicle);
      } else {
        success = await ref.read(vehiclesProvider.notifier).addVehicle(
              name: _nameController.text.trim(),
              mode: _selectedMode!,
              fuelType: _selectedFuelType ?? FuelType.none,
              efficiencyKmPerL: _parseDouble(_fuelEfficiencyController),
              fuelPricePerUnit: _parseDouble(_fuelPriceController) ??
                  _parseDouble(_electricityPriceController),
              efficiencyKwhPerKm:
                  _parseDouble(_electricEfficiencyController) != null
                      ? 1 / _parseDouble(_electricEfficiencyController)!
                      : null,
              perKmRate: _parseDouble(_farePerKmController),
              baseFare: _parseDouble(_baseFareController),
              ticketPrice: _parseDouble(_monthlyPassController),
              parkingCostDaily: _parseDouble(_parkingCostController) ?? 0,
              tollCostDaily: _parseDouble(_tollCostController) ?? 0,
            );
      }

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing ? 'Vehicle updated' : 'Vehicle added'),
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
        title: Text(_isEditing ? 'Edit Vehicle' : 'Add Vehicle'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.screenPadding),
          children: [
            _buildBasicInfo(),
            const SizedBox(height: 24),
            _buildModeSelection(),
            if (_selectedMode != null) ...[
              const SizedBox(height: 24),
              _buildModeSpecificFields(),
            ],
            const SizedBox(height: 24),
            _buildAdditionalCosts(),
            const SizedBox(height: 32),
            PrimaryButton(
              text: _isEditing ? 'Update Vehicle' : 'Add Vehicle',
              onPressed: _saveVehicle,
              isLoading: _isLoading,
              icon: Icons.save,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Basic Info',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        CustomTextField(
          controller: _nameController,
          label: 'Vehicle Name',
          hint: 'e.g., My Honda Civic, Metro Pass',
          prefixIcon: const Icon(Icons.label),
          validator: Validators.name,
          textCapitalization: TextCapitalization.words,
        ),
      ],
    );
  }

  Widget _buildModeSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Transport Mode',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: TransportMode.values.length,
          itemBuilder: (context, index) {
            final mode = TransportMode.values[index];
            final isSelected = _selectedMode == mode;
            return InkWell(
              onTap: () {
                setState(() {
                  _selectedMode = mode;
                  // Reset fuel type when mode changes
                  if (!mode.usesFuel) {
                    _selectedFuelType = null;
                  }
                });
              },
              borderRadius: BorderRadius.circular(12),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: isSelected
                      ? mode.color.withValues(alpha: 0.15)
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? mode.color : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      mode.icon,
                      size: 28,
                      color: isSelected
                          ? mode.color
                          : Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      mode.displayName,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: isSelected ? FontWeight.bold : null,
                            color: isSelected ? mode.color : null,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildModeSpecificFields() {
    final mode = _selectedMode!;

    if (mode == TransportMode.walk || mode == TransportMode.cycle) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: mode.color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.eco, color: mode.color),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                mode == TransportMode.walk
                    ? 'Walking is free and great for your health!'
                    : 'Cycling is eco-friendly and keeps you fit!',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: mode.color,
                    ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cost Details',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),

        // Fuel type selection for motorized vehicles
        if (mode.usesFuel) ...[
          CustomDropdown<FuelType>(
            label: 'Fuel Type',
            hint: 'Select fuel type',
            value: _selectedFuelType,
            prefixIcon: const Icon(Icons.local_gas_station),
            items: FuelType.values.map((type) {
              return DropdownMenuItem(
                value: type,
                child: Text(type.displayName),
              );
            }).toList(),
            onChanged: (value) => setState(() => _selectedFuelType = value),
          ),
          const SizedBox(height: 16),
        ],

        // Fuel efficiency for fuel-based vehicles
        if (_selectedFuelType != null && !_selectedFuelType!.isElectric) ...[
          NumberTextField(
            controller: _fuelEfficiencyController,
            label: 'Fuel Efficiency',
            hint: 'e.g., 15',
            unit: 'km/L',
            prefixIcon: const Icon(Icons.speed),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Required';
              return Validators.positiveNumber(value);
            },
          ),
          const SizedBox(height: 16),
          NumberTextField(
            controller: _fuelPriceController,
            label: 'Fuel Price',
            hint: 'e.g., 95',
            unit: '/L',
            prefixIcon: const Icon(Icons.attach_money),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Required';
              return Validators.positiveNumber(value);
            },
          ),
          const SizedBox(height: 16),
        ],

        // Electric efficiency for EVs
        if (_selectedFuelType?.isElectric ?? false) ...[
          NumberTextField(
            controller: _electricEfficiencyController,
            label: 'Electric Efficiency',
            hint: 'e.g., 6.5',
            unit: 'km/kWh',
            prefixIcon: const Icon(Icons.bolt),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Required';
              return Validators.positiveNumber(value);
            },
          ),
          const SizedBox(height: 16),
          NumberTextField(
            controller: _electricityPriceController,
            label: 'Electricity Price',
            hint: 'e.g., 8',
            unit: '/kWh',
            prefixIcon: const Icon(Icons.electrical_services),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Required';
              return Validators.positiveNumber(value);
            },
          ),
          const SizedBox(height: 16),
        ],

        // Public transport fields
        if (mode.isPublicTransport) ...[
          NumberTextField(
            controller: _farePerKmController,
            label: 'Fare per km',
            hint: 'e.g., 2.5',
            prefixIcon: const Icon(Icons.attach_money),
          ),
          const SizedBox(height: 16),
          NumberTextField(
            controller: _baseFareController,
            label: 'Base Fare',
            hint: 'e.g., 15',
            prefixIcon: const Icon(Icons.flag),
          ),
          const SizedBox(height: 16),
          NumberTextField(
            controller: _monthlyPassController,
            label: 'Monthly Pass Cost (Optional)',
            hint: 'Leave empty if no pass',
            prefixIcon: const Icon(Icons.credit_card),
          ),
        ],
      ],
    );
  }

  Widget _buildAdditionalCosts() {
    if (_selectedMode == null ||
        _selectedMode == TransportMode.walk ||
        _selectedMode == TransportMode.cycle) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Additional Costs (Optional)',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        NumberTextField(
          controller: _maintenanceCostController,
          label: 'Maintenance Cost',
          hint: 'e.g., 0.5',
          unit: '/km',
          prefixIcon: const Icon(Icons.build),
        ),
        const SizedBox(height: 16),
        NumberTextField(
          controller: _insuranceCostController,
          label: 'Insurance Cost',
          hint: 'e.g., 2000',
          unit: '/month',
          prefixIcon: const Icon(Icons.security),
        ),
        const SizedBox(height: 16),
        NumberTextField(
          controller: _parkingCostController,
          label: 'Parking Cost',
          hint: 'e.g., 50',
          unit: '/day',
          prefixIcon: const Icon(Icons.local_parking),
        ),
        const SizedBox(height: 16),
        NumberTextField(
          controller: _tollCostController,
          label: 'Toll Cost',
          hint: 'e.g., 30',
          unit: '/day',
          prefixIcon: const Icon(Icons.toll),
        ),
      ],
    );
  }
}
