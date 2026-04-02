import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'local_db_service.dart';
import 'sqlite_service.dart';
import '../providers/app_providers.dart';
import '../main.dart';

class UsageTrackerService {
  static const EventChannel _eventChannel = EventChannel('com.example.sad_cp/app_usage');
  static const MethodChannel _lockChannel = MethodChannel('com.example.sad_cp/app_lock');
  
  final LocalDbService _hiveDb;
  final SqliteService _sqliteDb;
  final Ref _ref;
  
  StreamSubscription? _subscription;
  String? _lastPackage;
  DateTime? _startTime;

  UsageTrackerService(this._ref, this._hiveDb, this._sqliteDb);

  void startMonitoring() {
    _subscription = _eventChannel.receiveBroadcastStream().listen((packageName) {
      _handleAppChange(packageName as String);
    });
    
    // Periodically update the native side with currently locked apps
    Timer.periodic(const Duration(minutes: 5), (timer) {
      _syncLockedApps();
    });
  }

  Future<void> _syncLockedApps() async {
    final lockedApps = _hiveDb.getLockedApps();
    try {
      await _lockChannel.invokeMethod('updateLockedApps', lockedApps);
    } catch (e) {
      print("Failed to sync locked apps: $e");
    }
  }

  void _handleAppChange(String packageName) async {
    final now = DateTime.now();

    // 1. Log previous session
    if (_lastPackage != null && _startTime != null) {
      final duration = now.difference(_startTime!).inSeconds;
      if (duration > 1) {
        await _sqliteDb.logSession(_lastPackage!, duration, 'general');
      }
    }

    _lastPackage = packageName;
    _startTime = now;

    // 2. Check if this is a monitored app and if limits are hit
    final profile = _hiveDb.getProfile();
    if (profile != null && profile.monitoredApps.contains(packageName)) {
      final usageSeconds = await _sqliteDb.getTodayUsageSeconds(packageName);
      final limitMinutes = profile.appLimits[packageName] ?? 30;
      final limitSeconds = limitMinutes * 60;

      if (usageSeconds >= limitSeconds) {
        // Limit exceeded! Trigger Friction Level 3
        _triggerFriction(packageName, 3);
      } else if (usageSeconds >= limitSeconds * 0.8) {
        // 80% limit reached. Trigger Friction Level 1
        _triggerFriction(packageName, 1);
      }
    }
    
    // 3. Check for active app lock (Punishment Module)
    if (_hiveDb.isAppLocked(packageName)) {
      // Native AccessibilityService should handle the redirect, 
      // but we sync just in case it's a new lock
      _syncLockedApps();
    }
  }

  void _triggerFriction(String packageName, int level) {
    final context = navigatorKey.currentContext;
    if (context != null) {
      _ref.read(frictionServiceProvider).showOverlay(context, packageName, level);
    }
  }

  void stopMonitoring() {
    _subscription?.cancel();
  }
}
