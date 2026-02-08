import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService extends ChangeNotifier {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  List<ConnectivityResult> _connectionStatus = [ConnectivityResult.none];
  bool _isInitialized = false;

  List<ConnectivityResult> get connectionStatus => _connectionStatus;
  bool get isConnected => !_connectionStatus.contains(ConnectivityResult.none);
  bool get isWifi => _connectionStatus.contains(ConnectivityResult.wifi);
  bool get isMobile => _connectionStatus.contains(ConnectivityResult.mobile);
  bool get isEthernet => _connectionStatus.contains(ConnectivityResult.ethernet);
  bool get isInitialized => _isInitialized;

  Future<void> init() async {
    if (_isInitialized) return;

    try {
      _connectionStatus = await _connectivity.checkConnectivity();

      _subscription = _connectivity.onConnectivityChanged.listen(_onConnectivityChanged);

      _isInitialized = true;
      debugPrint('Connectivity initialized: $_connectionStatus');
      notifyListeners();
    } catch (e) {
      debugPrint('Error initializing connectivity: $e');
      _connectionStatus = [ConnectivityResult.none];
    }
  }

  void _onConnectivityChanged(List<ConnectivityResult> result) {
    _connectionStatus = result;
    debugPrint('Connectivity changed: $result');
    notifyListeners();
  }

  Future<bool> checkConnectivity() async {
    try {
      final result = await _connectivity.checkConnectivity();
      _connectionStatus = result;
      notifyListeners();
      return !result.contains(ConnectivityResult.none);
    } catch (e) {
      debugPrint('Error checking connectivity: $e');
      return false;
    }
  }

  String getConnectionTypeString() {
    if (!isConnected) return 'Offline';

    final types = <String>[];
    if (isWifi) types.add('WiFi');
    if (isMobile) types.add('Mobile Data');
    if (isEthernet) types.add('Ethernet');

    return types.isEmpty ? 'Connected' : types.join(', ');
  }

  String getConnectionIcon() {
    if (!isConnected) return '📵';
    if (isWifi) return '📶';
    if (isMobile) return '📱';
    if (isEthernet) return '🔌';
    return '🌐';
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
