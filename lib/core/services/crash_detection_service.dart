import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../errors/exceptions.dart';

/// Crash detection service using accelerometer
/// Monitors for sudden high-G impacts and triggers emergency protocols
class CrashDetectionService {
  CrashDetectionService({
    this.impactThreshold = 25.0, // m/s² (~2.5G)
    this.countdownDuration = const Duration(seconds: 30),
  });

  /// Threshold for detecting impact (in m/s²)
  final double impactThreshold;

  /// Countdown duration before auto-trigger
  final Duration countdownDuration;

  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  Timer? _countdownTimer;

  bool _isMonitoring = false;
  bool _isCountdownActive = false;
  DateTime? _lastImpactTime;

  // Callbacks
  VoidCallback? _onImpactDetected;
  VoidCallback? _onCountdownStarted;
  VoidCallback? _onCountdownCancelled;
  void Function(int)? _onCountdownTick;
  void Function(String)? _onEmergencyTriggered;

  bool get isMonitoring => _isMonitoring;
  bool get isCountdownActive => _isCountdownActive;

  /// Start monitoring accelerometer for crashes
  Future<void> startMonitoring({
    VoidCallback? onImpactDetected,
    VoidCallback? onCountdownStarted,
    VoidCallback? onCountdownCancelled,
    void Function(int)? onCountdownTick,
    void Function(String)? onEmergencyTriggered,
  }) async {
    if (_isMonitoring) return;

    _onImpactDetected = onImpactDetected;
    _onCountdownStarted = onCountdownStarted;
    _onCountdownCancelled = onCountdownCancelled;
    _onCountdownTick = onCountdownTick;
    _onEmergencyTriggered = onEmergencyTriggered;

    _isMonitoring = true;

    // Listen to accelerometer events
    _accelerometerSubscription = accelerometerEventStream().listen(
      _handleAccelerometerEvent,
      onError: (Object error) {
        debugPrint('Accelerometer error: $error');
        stopMonitoring();
      },
    );

    debugPrint('Crash detection started (threshold: ${impactThreshold}m/s²)');
  }

  /// Stop monitoring
  void stopMonitoring() {
    _accelerometerSubscription?.cancel();
    _accelerometerSubscription = null;
    _countdownTimer?.cancel();
    _countdownTimer = null;
    _isMonitoring = false;
    _isCountdownActive = false;
    debugPrint('Crash detection stopped');
  }

  /// Handle accelerometer data
  void _handleAccelerometerEvent(AccelerometerEvent event) {
    // Calculate magnitude of acceleration vector
    final magnitude = sqrt(
      event.x * event.x + event.y * event.y + event.z * event.z,
    );

    // Subtract gravity (9.8 m/s²) to get net acceleration
    final netAcceleration = (magnitude - 9.8).abs();

    // Debounce: ignore if impact detected in last 5 seconds
    if (_lastImpactTime != null &&
        DateTime.now().difference(_lastImpactTime!) <
            const Duration(seconds: 5)) {
      return;
    }

    // Check if acceleration exceeds threshold
    if (netAcceleration > impactThreshold) {
      _lastImpactTime = DateTime.now();
      _onImpactDetected?.call();
      _startCountdown();

      debugPrint(
          '⚠️ IMPACT DETECTED: ${netAcceleration.toStringAsFixed(2)} m/s²',);
    }
  }

  /// Start countdown timer
  void _startCountdown() {
    if (_isCountdownActive) return;

    _isCountdownActive = true;
    _onCountdownStarted?.call();

    int secondsRemaining = countdownDuration.inSeconds;

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      secondsRemaining--;
      _onCountdownTick?.call(secondsRemaining);

      if (secondsRemaining <= 0) {
        timer.cancel();
        _triggerEmergency();
      }
    });
  }

  /// Cancel countdown
  void cancelCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    _isCountdownActive = false;
    _onCountdownCancelled?.call();
    debugPrint('✅ Countdown cancelled by user');
  }

  /// Trigger emergency SOS
  Future<void> _triggerEmergency() async {
    _isCountdownActive = false;
    debugPrint('🚨 EMERGENCY TRIGGERED');

    try {
      final location = await _getCurrentLocation();
      final message = await _buildEmergencyMessage(location);
      _onEmergencyTriggered?.call(message);
    } catch (e) {
      debugPrint('Error triggering emergency: $e');
      _onEmergencyTriggered
          ?.call('Emergency detected but location unavailable');
    }
  }

  /// Get current location
  Future<Position?> _getCurrentLocation() async {
    try {
      final hasPermission = await Geolocator.checkPermission();
      if (hasPermission == LocationPermission.denied ||
          hasPermission == LocationPermission.deniedForever) {
        return null;
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 5),
      );
    } catch (e) {
      debugPrint('Location error: $e');
      return null;
    }
  }

  /// Build emergency message
  Future<String> _buildEmergencyMessage(Position? position) async {
    final buffer = StringBuffer('🚨 EMERGENCY ALERT! 🚨\n\n')
      ..write('CommuteIQ detected a potential crash.\n')
      ..write('Time: ${DateTime.now()}\n\n');

    if (position != null) {
      final lat = position.latitude.toStringAsFixed(6);
      final lon = position.longitude.toStringAsFixed(6);
      buffer
        ..write('📍 Location:\n')
        ..write('https://maps.google.com/?q=$lat,$lon\n\n');
    } else {
      buffer.write('📍 Location: Unavailable\n\n');
    }

    buffer.write('Please check on me immediately!');

    return buffer.toString();
  }

  /// Send emergency SMS to contacts using url_launcher
  Future<void> sendEmergencySMS({
    required List<String> phoneNumbers,
    Position? location,
  }) async {
    if (phoneNumbers.isEmpty) {
      throw const AppException(
        message: 'No emergency contacts configured',
        code: 'E-SOS',
      );
    }

    try {
      final message = await _buildEmergencyMessage(location);
      final encodedMessage = Uri.encodeComponent(message);
      
      // Send SMS to each contact using url_launcher
      for (final phoneNumber in phoneNumbers) {
        final smsUri = Uri.parse('sms:$phoneNumber?body=$encodedMessage');
        if (await canLaunchUrl(smsUri)) {
          await launchUrl(smsUri);
        }
      }

      debugPrint('Emergency SMS sent to ${phoneNumbers.length} contacts');
    } catch (e) {
      throw AppException(
        message: 'Failed to send emergency SMS: $e',
        code: 'E-SMS',
      );
    }
  }

  /// Call emergency contact
  Future<void> callEmergencyContact(String phoneNumber) async {
    final uri = Uri(scheme: 'tel', path: phoneNumber);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw AppException(
        message: 'Cannot make phone call to $phoneNumber',
        code: 'E-CALL',
      );
    }
  }

  /// Manual trigger for testing
  Future<void> triggerTestEmergency() async {
    debugPrint('🧪 TEST EMERGENCY TRIGGERED');
    await _triggerEmergency();
  }

  /// Dispose and cleanup
  void dispose() {
    stopMonitoring();
  }
}
