import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Service to monitor network connectivity
class ConnectivityService {
  ConnectivityService(this._connectivity) {
    _init();
  }
  final Connectivity _connectivity;
  StreamSubscription<ConnectivityResult>? _subscription;

  bool _isOnline = true;
  bool get isOnline => _isOnline;

  final _connectivityController = StreamController<bool>.broadcast();
  Stream<bool> get onConnectivityChanged => _connectivityController.stream;

  Future<void> _init() async {
    // Check initial connectivity
    final result = await _connectivity.checkConnectivity();
    _isOnline = _hasConnection(result);
    _connectivityController.add(_isOnline);

    // Listen to connectivity changes
    _subscription = _connectivity.onConnectivityChanged.listen((result) {
      _isOnline = _hasConnection(result);
      _connectivityController.add(_isOnline);
    });
  }

  bool _hasConnection(ConnectivityResult result) {
    return result == ConnectivityResult.mobile ||
        result == ConnectivityResult.wifi ||
        result == ConnectivityResult.ethernet;
  }

  /// Check current connectivity
  Future<bool> checkConnectivity() async {
    final result = await _connectivity.checkConnectivity();
    return _isOnline = _hasConnection(result);
  }

  /// Get connection type
  Future<String> getConnectionType() async {
    final result = await _connectivity.checkConnectivity();

    if (result == ConnectivityResult.wifi) {
      return 'wifi';
    } else if (result == ConnectivityResult.mobile) {
      return 'mobile';
    } else if (result == ConnectivityResult.ethernet) {
      return 'ethernet';
    } else {
      return 'none';
    }
  }

  void dispose() {
    _subscription?.cancel();
    _connectivityController.close();
  }
}
