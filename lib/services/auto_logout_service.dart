import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/user_response_model.dart';
import '../providers/auth_provider.dart';

class AutoLogoutService {
  static AutoLogoutService? _instance;
  static AutoLogoutService get instance => _instance ??= AutoLogoutService._();

  AutoLogoutService._();

  Timer? _timeoutTimer;
  Timer? _idleTimer;
  Timer? _gestureTimer;
  Timer? _minimizeTimer;

  List<EventLogout> _eventLogoutSettings = [];
  AuthProvider? _authProvider;
  DateTime? _lastActivityTime;
  bool _isInitialized = false;
  bool _isAppInBackground = false;

  // Initialize the service with event logout settings
  void initialize(
      List<EventLogout> eventLogoutSettings, AuthProvider authProvider) {
    debugPrint('🔄 AutoLogoutService.initialize()');
    _eventLogoutSettings = eventLogoutSettings;
    _authProvider = authProvider;
    _lastActivityTime = DateTime.now();
    _isInitialized = true;

    _startTimers();
    _setupAppLifecycleListener();

    debugPrint(
        '✅ AutoLogoutService initialized with ${_eventLogoutSettings.length} events');
  }

  // Start all timers based on event logout settings
  void _startTimers() {
    if (!_isInitialized) return;

    _cancelAllTimers();

    for (final event in _eventLogoutSettings) {
      switch (event.namaEventLogout) {
        case 'timeout_session':
          _startTimeoutTimer(event.jumlahWaktuDurasi);
          break;
        case 'idle':
          _startIdleTimer(event.jumlahWaktuDurasi);
          break;
        case 'gesture':
          _startGestureTimer(event.jumlahWaktuDurasi);
          break;
        case 'minimize':
          _startMinimizeTimer(event.jumlahWaktuDurasi);
          break;
      }
    }
  }

  // Start timeout session timer (24 hours by default)
  void _startTimeoutTimer(int minutes) {
    final duration = Duration(minutes: minutes);
    debugPrint('🕐 Starting timeout timer for $minutes minutes');

    _timeoutTimer = Timer(duration, () {
      debugPrint('⏰ Session timeout - logging out user');
      _performLogout('Session timeout');
    });
  }

  // Start idle timer
  void _startIdleTimer(int minutes) {
    final duration = Duration(minutes: minutes);
    debugPrint('😴 Starting idle timer for $minutes minutes');

    _idleTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (_lastActivityTime != null) {
        final inactiveTime = DateTime.now().difference(_lastActivityTime!);
        if (inactiveTime >= duration) {
          debugPrint(
              '😴 User idle for ${inactiveTime.inMinutes} minutes - logging out');
          _performLogout('User idle');
        }
      }
    });
  }

  // Start gesture timer (for touch/interaction timeout)
  void _startGestureTimer(int minutes) {
    final duration = Duration(minutes: minutes);
    debugPrint('👆 Starting gesture timer for $minutes minutes');

    _gestureTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      if (_lastActivityTime != null) {
        final inactiveTime = DateTime.now().difference(_lastActivityTime!);
        if (inactiveTime >= duration) {
          debugPrint(
              '👆 No gesture for ${inactiveTime.inMinutes} minutes - logging out');
          _performLogout('No user gesture');
        }
      }
    });
  }

  // Start minimize timer (when app goes to background)
  void _startMinimizeTimer(int minutes) {
    debugPrint('📱 Minimize timer duration: $minutes minutes');

    // Timer will be started when app goes to background
    // This is handled in app lifecycle listener
  }

  // Setup app lifecycle listener for minimize detection
  void _setupAppLifecycleListener() {
    SystemChannels.lifecycle.setMessageHandler((message) {
      debugPrint('📱 App lifecycle: $message');

      switch (message) {
        case 'AppLifecycleState.paused':
          _handleAppPaused();
          break;
        case 'AppLifecycleState.resumed':
          _handleAppResumed();
          break;
        case 'AppLifecycleState.inactive':
          _handleAppInactive();
          break;
        case 'AppLifecycleState.detached':
          _handleAppDetached();
          break;
      }
      return Future.value();
    });
  }

  // Handle app paused (minimized)
  void _handleAppPaused() {
    debugPrint('📱 App paused/minimized');
    _isAppInBackground = true;

    // Start minimize timer if configured
    final minimizeEvent = _eventLogoutSettings.firstWhere(
      (event) => event.namaEventLogout == 'minimize',
      orElse: () => EventLogout(
        idMEventLogout: 0,
        namaEventLogout: 'minimize',
        jumlahWaktuDurasi: 1,
      ),
    );

    if (minimizeEvent.idMEventLogout > 0) {
      final duration = Duration(minutes: minimizeEvent.jumlahWaktuDurasi);
      _minimizeTimer = Timer(duration, () {
        debugPrint(
            '📱 App minimized for ${minimizeEvent.jumlahWaktuDurasi} minutes - logging out');
        _performLogout('App minimized');
      });
    }
  }

  // Handle app resumed (back from background)
  void _handleAppResumed() {
    debugPrint('📱 App resumed');
    _isAppInBackground = false;
    _minimizeTimer?.cancel();
    _updateLastActivity();
  }

  // Handle app inactive
  void _handleAppInactive() {
    debugPrint('📱 App inactive');
  }

  // Handle app detached
  void _handleAppDetached() {
    debugPrint('📱 App detached');
    _cancelAllTimers();
  }

  // Update last activity time (call this on user interactions)
  void updateLastActivity() {
    if (!_isInitialized || _isAppInBackground) return;

    _lastActivityTime = DateTime.now();
    debugPrint('🔄 Activity updated: $_lastActivityTime');
  }

  // Internal method to update last activity
  void _updateLastActivity() {
    _lastActivityTime = DateTime.now();
  }

  // Perform logout
  void _performLogout(String reason) {
    debugPrint('🚪 Performing auto logout: $reason');

    if (_authProvider != null) {
      _authProvider!.logout(isAutoLogout: true); // Mark as auto logout
    }

    _cancelAllTimers();
    _cleanup();
  }

  // Cancel all timers
  void _cancelAllTimers() {
    _timeoutTimer?.cancel();
    _idleTimer?.cancel();
    _gestureTimer?.cancel();
    _minimizeTimer?.cancel();

    _timeoutTimer = null;
    _idleTimer = null;
    _gestureTimer = null;
    _minimizeTimer = null;
  }

  // Reset all timers (call when user performs activity)
  void resetTimers() {
    if (!_isInitialized) return;

    updateLastActivity();
    _startTimers();
  }

  // Stop the service
  void stop() {
    debugPrint('🛑 AutoLogoutService stopped');
    _cancelAllTimers();
    _cleanup();
  }

  // Cleanup resources
  void _cleanup() {
    _eventLogoutSettings.clear();
    _authProvider = null;
    _lastActivityTime = null;
    _isInitialized = false;
    _isAppInBackground = false;
  }

  // Dispose the service
  void dispose() {
    stop();
    _instance = null;
  }

  // Get current status for debugging
  Map<String, dynamic> getStatus() {
    return {
      'isInitialized': _isInitialized,
      'isAppInBackground': _isAppInBackground,
      'lastActivityTime': _lastActivityTime?.toIso8601String(),
      'eventLogoutSettings': _eventLogoutSettings
          .map((e) => {
                'name': e.namaEventLogout,
                'duration': e.jumlahWaktuDurasi,
              })
          .toList(),
      'activeTimers': {
        'timeout': _timeoutTimer?.isActive ?? false,
        'idle': _idleTimer?.isActive ?? false,
        'gesture': _gestureTimer?.isActive ?? false,
        'minimize': _minimizeTimer?.isActive ?? false,
      },
    };
  }
}
