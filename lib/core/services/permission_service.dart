import 'dart:io';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionStatusSnapshot {
  final bool locationGranted;
  final bool notificationGranted;
  final bool exactAlarmGranted;
  final bool batteryUnrestricted;
  final String manufacturer;

  const PermissionStatusSnapshot({
    required this.locationGranted,
    required this.notificationGranted,
    required this.exactAlarmGranted,
    required this.batteryUnrestricted,
    required this.manufacturer,
  });

  bool get allAlarmChecksReady =>
      notificationGranted && exactAlarmGranted && batteryUnrestricted;
}

class PermissionService {
  static const _channel = MethodChannel('com.muslimprayertimes.app/system');

  Future<PermissionStatusSnapshot> checkAll() async {
    final loc = await Permission.locationWhenInUse.isGranted;
    final notif = await Permission.notification.isGranted;
    bool exact = true;
    bool battery = true;
    String mfr = 'Android';

    if (Platform.isAndroid) {
      try {
        exact = await _channel.invokeMethod<bool>('canScheduleExactAlarms') ?? true;
        battery = await _channel.invokeMethod<bool>('isIgnoringBatteryOptimizations') ?? true;
        mfr = await _channel.invokeMethod<String>('getManufacturer') ?? 'Android';
      } catch (_) {}
    }

    return PermissionStatusSnapshot(
      locationGranted: loc,
      notificationGranted: notif,
      exactAlarmGranted: exact,
      batteryUnrestricted: battery,
      manufacturer: mfr,
    );
  }

  /// Smart single button action: routes user directly to the next missing restriction screen
  Future<void> fixNextMissingRestriction() async {
    final snap = await checkAll();
    if (!snap.notificationGranted) {
      final res = await Permission.notification.request();
      if (!res.isGranted && Platform.isAndroid) {
        await _channel.invokeMethod('openNotificationSettings');
      }
      return;
    }
    if (Platform.isAndroid && !snap.exactAlarmGranted) {
      await _channel.invokeMethod('openExactAlarmSettings');
      return;
    }
    if (Platform.isAndroid && !snap.batteryUnrestricted) {
      await _channel.invokeMethod('openBatteryOptimizationSettings');
      return;
    }
    if (Platform.isAndroid) {
      await _channel.invokeMethod('openOemAutoStart');
    }
  }

  Future<void> openOemAutoStart() async {
    if (Platform.isAndroid) {
      await _channel.invokeMethod('openOemAutoStart');
    }
  }

  Future<bool> requestCameraOnlyForStreak() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }
}
