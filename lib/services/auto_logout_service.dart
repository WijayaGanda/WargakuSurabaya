import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

  // Storage keys for persistence
  static const String _lastActivityKey = 'auto_logout_last_activity';
  static const String _eventLogoutKey = 'auto_logout_event_settings';
  static const String _sessionStartKey = 'auto_logout_session_start';

  // Initialize the service with event logout settings
  void initialize(
      List<EventLogout> eventLogoutSettings, AuthProvider authProvider) {
    debugPrint('🔄 AutoLogoutService.initialize()');
    _eventLogoutSettings = eventLogoutSettings;
    _authProvider = authProvider;
    _isInitialized = true;

    // Save event logout settings to storage for persistence
    _saveEventLogoutSettings();

    // Restore last activity time or set to now
    _restoreLastActivity();

    // Check if session should be logged out based on stored activity
    if (_shouldLogoutOnInitialize()) {
      debugPrint('⚠️ Session expired while app was closed - logging out');
      _performLogout('Session expired while app was closed');
      return;
    }

    _startTimers();
    _setupAppLifecycleListener();

    debugPrint(
        '✅ AutoLogoutService initialized with ${_eventLogoutSettings.length} events');
  }

  // Check if the service was already initialized before app close
  Future<bool> wasInitializedBefore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.containsKey(_eventLogoutKey);
    } catch (e) {
      return false;
    }
  }

  // Restore auto logout service from storage (call on app start)
  Future<void> restoreFromStorage(AuthProvider authProvider) async {
    debugPrint('🔄 AutoLogoutService.restoreFromStorage()');

    if (!await wasInitializedBefore()) {
      debugPrint(
          '⚠️ AutoLogoutService was not initialized before, skipping restore');
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? eventLogoutJson = prefs.getString(_eventLogoutKey);

      if (eventLogoutJson != null) {
        // Restore event logout settings
        final List<dynamic> eventLogoutList = json.decode(eventLogoutJson);
        _eventLogoutSettings =
            eventLogoutList.map((json) => EventLogout.fromJson(json)).toList();

        _authProvider = authProvider;
        _isInitialized = true;

        // Restore last activity time
        _restoreLastActivity();

        // Check if session should be logged out
        if (_shouldLogoutOnInitialize()) {
          debugPrint('⚠️ Session expired while app was closed - logging out');
          _performLogout('Session expired while app was closed');
          return;
        }

        // Restart timers
        _startTimers();
        _setupAppLifecycleListener();

        debugPrint('✅ AutoLogoutService restored from storage');
      }
    } catch (e) {
      debugPrint('❌ Error restoring AutoLogoutService: $e');
    }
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
    _saveLastActivity(); // Save current state when app goes to background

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
    debugPrint('📱 App detached - saving state before close');
    _saveLastActivity(); // Save current state before app closes
    _cancelAllTimers();
  }

  // Update last activity time (call this on user interactions)
  void updateLastActivity() {
    if (!_isInitialized || _isAppInBackground) return;

    _lastActivityTime = DateTime.now();
    _saveLastActivity();
    // debugPrint('🔄 Activity updated: $_lastActivityTime');
  }

  // Internal method to update last activity
  void _updateLastActivity() {
    _lastActivityTime = DateTime.now();
    _saveLastActivity();
  }

  // Save event logout settings to storage
  Future<void> _saveEventLogoutSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> eventLogoutJson = _eventLogoutSettings
          .map((event) => {
                'id_m_event_logout': event.idMEventLogout,
                'nama_event_logout': event.namaEventLogout,
                'jumlah_waktu_durasi': event.jumlahWaktuDurasi,
              })
          .toList();

      await prefs.setString(_eventLogoutKey, json.encode(eventLogoutJson));
      debugPrint('💾 Event logout settings saved to storage');
    } catch (e) {
      debugPrint('❌ Error saving event logout settings: $e');
    }
  }

  // Save last activity time to storage
  Future<void> _saveLastActivity() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_lastActivityTime != null) {
        await prefs.setString(
            _lastActivityKey, _lastActivityTime!.toIso8601String());
      }
    } catch (e) {
      debugPrint('❌ Error saving last activity: $e');
    }
  }

  // Restore last activity time from storage
  Future<void> _restoreLastActivity() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? lastActivityString = prefs.getString(_lastActivityKey);

      if (lastActivityString != null) {
        _lastActivityTime = DateTime.parse(lastActivityString);
        debugPrint('🔄 Last activity restored: $_lastActivityTime');
      } else {
        _lastActivityTime = DateTime.now();
        _saveLastActivity();
        debugPrint('🔄 Last activity set to now: $_lastActivityTime');
      }
    } catch (e) {
      debugPrint('❌ Error restoring last activity: $e');
      _lastActivityTime = DateTime.now();
      _saveLastActivity();
    }
  }

  // Check if session should be logged out on initialize
  bool _shouldLogoutOnInitialize() {
    if (_lastActivityTime == null) return false;

    final now = DateTime.now();

    // Check timeout_session event
    final timeoutEvent = _eventLogoutSettings.firstWhere(
      (event) => event.namaEventLogout == 'timeout_session',
      orElse: () => EventLogout(
        idMEventLogout: 0,
        namaEventLogout: 'timeout_session',
        jumlahWaktuDurasi: 1440, // 24 hours default
      ),
    );

    if (timeoutEvent.idMEventLogout > 0) {
      final timeoutDuration = Duration(minutes: timeoutEvent.jumlahWaktuDurasi);
      final timeSinceLastActivity = now.difference(_lastActivityTime!);

      if (timeSinceLastActivity >= timeoutDuration) {
        debugPrint(
            '⚠️ Session timeout: ${timeSinceLastActivity.inMinutes} minutes since last activity');
        return true;
      }
    }

    // Check idle event
    final idleEvent = _eventLogoutSettings.firstWhere(
      (event) => event.namaEventLogout == 'idle',
      orElse: () => EventLogout(
        idMEventLogout: 0,
        namaEventLogout: 'idle',
        jumlahWaktuDurasi: 30, // 30 minutes default
      ),
    );

    if (idleEvent.idMEventLogout > 0) {
      final idleDuration = Duration(minutes: idleEvent.jumlahWaktuDurasi);
      final timeSinceLastActivity = now.difference(_lastActivityTime!);

      if (timeSinceLastActivity >= idleDuration) {
        debugPrint(
            '⚠️ Idle timeout: ${timeSinceLastActivity.inMinutes} minutes since last activity');
        return true;
      }
    }

    return false;
  }

  // Perform logout
  void _performLogout(String reason) {
    debugPrint('🚪 Performing auto logout: $reason');
    debugPrint('🚪 Last activity: $_lastActivityTime');
    debugPrint('🚪 Current time: ${DateTime.now()}');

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
    _clearStorageData();
  }

  // Clear storage data
  Future<void> _clearStorageData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_eventLogoutKey);
      await prefs.remove(_lastActivityKey);
      await prefs.remove(_sessionStartKey);
      debugPrint('🧹 AutoLogoutService storage data cleared');
    } catch (e) {
      debugPrint('❌ Error clearing storage data: $e');
    }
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
                'id': e.idMEventLogout,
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

  // Debug method to check session validity
  Future<Map<String, dynamic>> checkSessionValidity() async {
    final now = DateTime.now();
    final Map<String, dynamic> result = {
      'currentTime': now.toIso8601String(),
      'lastActivity': _lastActivityTime?.toIso8601String(),
      'sessionValid': true,
      'checks': <String, dynamic>{},
    };

    if (_lastActivityTime == null) {
      result['sessionValid'] = false;
      result['reason'] = 'No last activity time';
      return result;
    }

    final timeSinceLastActivity = now.difference(_lastActivityTime!);

    for (final event in _eventLogoutSettings) {
      final duration = Duration(minutes: event.jumlahWaktuDurasi);
      final isExpired = timeSinceLastActivity >= duration;

      result['checks'][event.namaEventLogout] = {
        'duration': event.jumlahWaktuDurasi,
        'timeSinceLastActivity': timeSinceLastActivity.inMinutes,
        'isExpired': isExpired,
        'isActive': event.idMEventLogout > 0,
      };

      if (isExpired && event.idMEventLogout > 0) {
        result['sessionValid'] = false;
        result['reason'] = 'Expired due to ${event.namaEventLogout}';
      }
    }

    return result;
  }
}
