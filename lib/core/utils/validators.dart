import '../constants/app_constants.dart';

/// Input validation utilities
class Validators {
  Validators._();

  /// Validate required field
  static String? required(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? 'This field'} is required';
    }
    return null;
  }

  /// Validate distance
  static String? distance(String? value) {
    if (value == null || value.isEmpty) {
      return 'Distance is required';
    }

    final distance = double.tryParse(value);
    if (distance == null) {
      return 'Enter a valid number';
    }

    if (distance <= 0) {
      return 'Distance must be greater than 0';
    }

    if (distance > AppConstants.maxDistanceKm) {
      return 'Distance cannot exceed ${AppConstants.maxDistanceKm} km';
    }

    return null;
  }

  /// Validate cost/price
  static String? cost(String? value, {String? fieldName}) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? 'Cost'} is required';
    }

    final cost = double.tryParse(value);
    if (cost == null) {
      return 'Enter a valid number';
    }

    if (cost < 0) {
      return '${fieldName ?? 'Cost'} cannot be negative';
    }

    return null;
  }

  /// Validate positive number (optional field)
  static String? positiveNumber(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Optional field, so empty is valid
    }

    final number = double.tryParse(value);
    if (number == null) {
      return 'Enter a valid number';
    }

    if (number < 0) {
      return 'Value cannot be negative';
    }

    return null;
  }

  /// Validate phone number
  static String? phone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }

    // Remove all non-digit characters for validation
    final digitsOnly = value.replaceAll(RegExp('[^0-9]'), '');

    if (digitsOnly.length < 10) {
      return 'Phone number must be at least 10 digits';
    }

    if (digitsOnly.length > 15) {
      return 'Phone number is too long';
    }

    return null;
  }

  /// Validate fuel efficiency
  static String? fuelEfficiency(String? value) {
    if (value == null || value.isEmpty) {
      return 'Fuel efficiency is required';
    }

    final efficiency = double.tryParse(value);
    if (efficiency == null) {
      return 'Enter a valid number';
    }

    if (efficiency <= 0) {
      return 'Efficiency must be greater than 0';
    }

    if (efficiency > 100) {
      return 'Please enter a realistic value';
    }

    return null;
  }

  /// Validate work days
  static String? workDays(String? value) {
    if (value == null || value.isEmpty) {
      return 'Work days is required';
    }

    final days = int.tryParse(value);
    if (days == null) {
      return 'Enter a valid number';
    }

    if (days < 0) {
      return 'Work days cannot be negative';
    }

    if (days > AppConstants.maxWorkDays) {
      return 'Work days cannot exceed ${AppConstants.maxWorkDays}';
    }

    return null;
  }

  /// Validate phone number
  static String? phoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }

    final cleaned = value.replaceAll(RegExp(r'[\s\-\(\)]'), '');

    if (!RegExp(r'^[\+]?[0-9]{10,15}$').hasMatch(cleaned)) {
      return 'Enter a valid phone number';
    }

    return null;
  }

  /// Validate email
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    if (!RegExp(r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,4}$').hasMatch(value)) {
      return 'Enter a valid email';
    }

    return null;
  }

  /// Validate name
  static String? name(String? value, {int minLength = 2, int maxLength = 50}) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }

    if (value.trim().length < minLength) {
      return 'Name must be at least $minLength characters';
    }

    if (value.trim().length > maxLength) {
      return 'Name cannot exceed $maxLength characters';
    }

    return null;
  }

  /// Validate battery capacity (EV)
  static String? batteryCapacity(String? value) {
    if (value == null || value.isEmpty) {
      return 'Battery capacity is required';
    }

    final capacity = double.tryParse(value);
    if (capacity == null) {
      return 'Enter a valid number';
    }

    if (capacity <= 0) {
      return 'Capacity must be greater than 0';
    }

    if (capacity > 200) {
      return 'Please enter a realistic value';
    }

    return null;
  }

  /// Validate range (EV)
  static String? range(String? value) {
    if (value == null || value.isEmpty) {
      return 'Range is required';
    }

    final range = double.tryParse(value);
    if (range == null) {
      return 'Enter a valid number';
    }

    if (range <= 0) {
      return 'Range must be greater than 0';
    }

    if (range > 1000) {
      return 'Please enter a realistic value';
    }

    return null;
  }

  /// Validate positive integer
  static String? positiveInt(String? value, {String? fieldName}) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? 'Value'} is required';
    }

    final number = int.tryParse(value);
    if (number == null) {
      return 'Enter a valid number';
    }

    if (number <= 0) {
      return '${fieldName ?? 'Value'} must be greater than 0';
    }

    return null;
  }

  /// Validate positive double
  static String? positiveDouble(String? value, {String? fieldName}) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? 'Value'} is required';
    }

    final number = double.tryParse(value);
    if (number == null) {
      return 'Enter a valid number';
    }

    if (number <= 0) {
      return '${fieldName ?? 'Value'} must be greater than 0';
    }

    return null;
  }

  /// Combine multiple validators
  static String? Function(String?) combine(
      List<String? Function(String?)> validators,) {
    return (value) {
      for (final validator in validators) {
        final error = validator(value);
        if (error != null) return error;
      }
      return null;
    };
  }
}
