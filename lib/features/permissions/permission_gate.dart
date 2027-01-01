import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/providers/app_provider.dart';
import '../../core/theme/app_theme.dart';

class PermissionGate extends StatefulWidget {
  final Widget child;
  const PermissionGate({super.key, required this.child});

  @override
  State<PermissionGate> createState() => _PermissionGateState();
}

class _Need {
  final IconData icon;
  final String title, why;
  final Future<void> Function() grant;
  const _Need(this.icon, this.title, this.why, this.grant);
}

class _PermissionGateState extends State<PermissionGate> with WidgetsBindingObserver {
  static const _system = MethodChannel('com.muslimprayertimes.app/system');
  List<_Need>? _missing;
  bool _wasBlocked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  Future<void> _open(String method) => _system.invokeMethod(method);

  Future<void> _check() async {
    final p = context.read<AppProvider>();
    final snap = await p.permissionService.checkAll();
    final restricted =
        await _system.invokeMethod<bool>('isBackgroundRestricted') ?? false;
    final prefs = await SharedPreferences.getInstance();
    final needsAutoStart = RegExp('xiaomi|redmi|poco|tecno|infinix|itel|oppo|vivo|realme|oneplus|huawei|honor')
        .hasMatch(snap.manufacturer.toLowerCase());
    final missing = <_Need>[
      if (!snap.notificationGranted)
        _Need(Icons.notifications_active, 'Notifications',
            'To show each prayer time and the Stop Azan button.', () async {
          final r = await Permission.notification.request();
          if (!r.isGranted) await _open('openNotificationSettings');
        }),
      if (!snap.exactAlarmGranted)
        _Need(Icons.alarm, 'Exact alarms', 'So the Azan starts at the exact minute.',
            () => _open('openExactAlarmSettings')),
      if (restricted)
        _Need(Icons.sync, 'Background running',
            'Allow background usage so alarms work when the app is closed.',
            () => _open('openAppDetails')),
      if (!snap.batteryUnrestricted)
        _Need(Icons.battery_charging_full, 'Ignore battery optimization',
            'Stops the phone from delaying or blocking the Azan.',
            () => _open('openBatteryOptimizationSettings')),
      if (needsAutoStart && !(prefs.getBool('autostart_done') ?? false))
        _Need(Icons.restart_alt, 'Auto start',
            'Turn on Auto Start for this app, then return and confirm.', () async {
          await _open('openOemAutoStart');
          if (!mounted) return;
          final done = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              content: const Text('Did you turn on Auto Start? If your phone has no such option, choose Yes.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Not yet')),
                TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Yes')),
              ],
            ),
          );
          if (done == true) await prefs.setBool('autostart_done', true);
          await _check();
        }),
      if (!(prefs.getBool('notif_limit_done') ?? false))
        _Need(Icons.notifications_paused, 'No daily notification limit',
            'Some phones limit each app to a few notifications a day. In notification settings, turn the limit off or set at least 50, if your phone has this option.',
            () async {
          await _open('openNotificationSettings');
          if (!mounted) return;
          final done = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              content: const Text('Is the limit off or at least 50? If your phone has no such option, choose Yes.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Not yet')),
                TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Yes')),
              ],
            ),
          );
          if (done == true) await prefs.setBool('notif_limit_done', true);
          await _check();
        }),
    ];
    if (!mounted) return;
    setState(() => _missing = missing);
    // Schedule again once everything has just been granted
    if (missing.isNotEmpty) {
      _wasBlocked = true;
    } else if (_wasBlocked && p.schedule != null) {
      _wasBlocked = false;
      await p.alarmService.scheduleAllAlarms(schedule: p.schedule!, settings: p.settings);
    }
  }

  @override
  Widget build(BuildContext context) {
    final missing = _missing;
    if (missing == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (missing.isEmpty) return widget.child;
    final need = missing.first;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(need.icon, size: 96, color: AppTheme.gold),
              const SizedBox(height: 24),
              Text(need.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text(need.why, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 12),
              const Text('Required for accurate prayer notifications and Azan.',
                  textAlign: TextAlign.center),
              const SizedBox(height: 32),
              FilledButton(onPressed: need.grant, child: const Text('Grant Permission')),
              const SizedBox(height: 12),
              Text('${missing.length} remaining', textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
