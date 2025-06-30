import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  final Connectivity _connectivity = Connectivity();
  StreamController<bool> connectionStatusController = StreamController<bool>.broadcast();

  Stream<bool> get connectionStatus => connectionStatusController.stream;

  // Initialize connectivity monitoring
  void initialize() {
    _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
    checkConnection();
  }

  // Check current connection status
  Future<bool> checkConnection() async {
    try {
      final List<ConnectivityResult> results = await _connectivity.checkConnectivity();
      final bool isConnected = !results.contains(ConnectivityResult.none);
      connectionStatusController.add(isConnected);
      return isConnected;
    } catch (e) {
      connectionStatusController.add(false);
      return false;
    }
  }

  // Update connection status when connectivity changes
  void _updateConnectionStatus(List<ConnectivityResult> results) {
    final bool isConnected = !results.contains(ConnectivityResult.none);
    connectionStatusController.add(isConnected);
  }

  // Get current connection type
  Future<String> getConnectionType() async {
    try {
      final List<ConnectivityResult> results = await _connectivity.checkConnectivity();
      
      if (results.contains(ConnectivityResult.wifi)) {
        return 'WiFi';
      } else if (results.contains(ConnectivityResult.mobile)) {
        return 'Mobile Data';
      } else if (results.contains(ConnectivityResult.ethernet)) {
        return 'Ethernet';
      } else if (results.contains(ConnectivityResult.vpn)) {
        return 'VPN';
      } else if (results.contains(ConnectivityResult.none)) {
        return 'No Connection';
      } else {
        return 'Unknown';
      }
    } catch (e) {
      return 'Unknown';
    }
  }

  // Dispose resources
  void dispose() {
    connectionStatusController.close();
  }
}