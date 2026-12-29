import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/models/models.dart';
import '../../core/providers/app_provider.dart';
import '../../core/theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final s = p.settings;
    final perms = p.permissions;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        const Text(
          'Settings',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),

        // All-in-One Permissions & Battery Restrictions Hub
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Alarm Reliability & Permissions',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
                const SizedBox(height: 8),
                if (perms != null) ...[
                  _permRow('Notifications', perms.notificationGranted),
                  _permRow('Exact Alarms', perms.exactAlarmGranted),
                  _permRow('Battery Unrestricted', perms.batteryUnrestricted),
                  _permRow('Location Access', perms.locationGranted),
                  const SizedBox(height: 4),
                  Text(
                    'Device detected: ${perms.manufacturer}',
                    style: TextStyle(
                        fontSize: 11.5, color: Theme.of(context).hintColor),
                  ),
                ],
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.emerald,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () async {
                    await p.permissionService.fixNextMissingRestriction();
                    await p.refreshPermissions();
                  },
                  icon: const Icon(Icons.security_rounded),
                  label: Text(p.strings.fixPermissions),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: p.permissionService.openOemAutoStart,
                        child: const Text('OEM Auto-Start'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: p.alarmService.showTestAzan,
                        child: const Text('Test Azan'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Tradition (Sunni / Shia) & Calculation Method
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Tradition / Fiqh (Prayer Times & Guides)',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                SegmentedButton<Tradition>(
                  segments: const [
                    ButtonSegment(value: Tradition.sunni, label: Text('Sunni')),
                    ButtonSegment(
                        value: Tradition.shia, label: Text('Shia (Jafari)')),
                  ],
                  selected: {s.tradition},
                  onSelectionChanged: (sel) {
                    final t = sel.first;
                    p.updateSettings(
                      s.copyWith(
                        tradition: t,
                        calculationMethod: t == Tradition.shia ? 0 : 1,
                      ),
                      refetch: true,
                    );
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: AppConstants.calculationMethods.containsKey(s.calculationMethod)
                      ? s.calculationMethod
                      : 1,
                  decoration: const InputDecoration(
                    labelText: 'Calculation Method',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: AppConstants.calculationMethods.entries
                      .map((e) => DropdownMenuItem(
                            value: e.key,
                            child: Text(e.value,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13)),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      p.updateSettings(s.copyWith(calculationMethod: v),
                          refetch: true);
                    }
                  },
                ),
                if (s.tradition == Tradition.sunni) ...[
                  const SizedBox(height: 10),
                  DropdownButtonFormField<int>(
                    value: s.asrSchool,
                    decoration: const InputDecoration(
                      labelText: 'Asr School',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: const [
                      DropdownMenuItem(value: 1, child: Text('Hanafi')),
                      DropdownMenuItem(value: 0, child: Text('Shafi / Maliki / Hanbali')),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        p.updateSettings(s.copyWith(asrSchool: v), refetch: true);
                      }
                    },
                  ),
                ],
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        // 23 Languages + Dark Mode + Daily Hadith Reminder
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.translate_rounded, color: AppTheme.emerald),
                title: const Text('Language (20+ Languages)'),
                subtitle: Text(AppConstants.supportedLanguages[s.languageCode] ?? 'English'),
                trailing: const Icon(Icons.search_rounded),
                onTap: () async {
                  var query = '';
                  final code = await showDialog<String>(
                    context: context,
                    builder: (ctx) => StatefulBuilder(
                      builder: (ctx, setLocal) {
                        final list = AppConstants.supportedLanguages.entries
                            .where((e) =>
                                e.value.toLowerCase().contains(query.toLowerCase()))
                            .toList();
                        return AlertDialog(
                          title: const Text('Select language'),
                          content: SizedBox(
                            width: double.maxFinite,
                            height: 360,
                            child: Column(
                              children: [
                                TextField(
                                  decoration: const InputDecoration(hintText: 'Search...'),
                                  onChanged: (v) => setLocal(() => query = v),
                                ),
                                Expanded(
                                  child: ListView(
                                    children: list
                                        .map((e) => ListTile(
                                              title: Text(e.value),
                                              onTap: () => Navigator.pop(ctx, e.key),
                                            ))
                                        .toList(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                  if (code != null) p.updateSettings(s.copyWith(languageCode: code));
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text('Dark Mode'),
                value: s.darkMode,
                onChanged: (v) => p.updateSettings(s.copyWith(darkMode: v)),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.menu_book_rounded),
                title: const Text('Daily Hadith Reminder'),
                subtitle: Text(
                    'Scheduled at ${s.dailyHadithHour.toString().padLeft(2, '0')}:${s.dailyHadithMinute.toString().padLeft(2, '0')}'),
                value: s.dailyHadithEnabled,
                onChanged: (v) =>
                    p.updateSettings(s.copyWith(dailyHadithEnabled: v)),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // 6 Alarm Toggles + Custom Offsets (-90 to +90 min)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '6 Azan Alarms & Time Offsets (±90 min)',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
                const SizedBox(height: 4),
                Text(
                  'Sunrise is optional. Replace custom_azan.mp3 in GitHub to change Azan audio.',
                  style: TextStyle(
                      fontSize: 11.5, color: Theme.of(context).hintColor),
                ),
                const Divider(),
                ...PrayerKey.values.map((key) {
                  final enabled = s.alarmsEnabled[key] ?? false;
                  final offset = s.offsets[key] ?? 0;
                  return Column(
                    children: [
                      SwitchListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          key == PrayerKey.sunrise
                              ? 'Sunrise (Optional 6th Alarm)'
                              : key.label,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Builder(builder: (context) {
                          final time = p.schedule?.times[key];
                          final shift = 'Offset: ${offset > 0 ? "+$offset" : "$offset"} min';
                          if (time == null) return Text(shift);
                          final format = MaterialLocalizations.of(context);
                          String show(DateTime d) =>
                              format.formatTimeOfDay(TimeOfDay.fromDateTime(d));
                          final when = offset == 0
                              ? 'At Prayer Time'
                              : '${offset.abs()} min ${offset < 0 ? "Before" : "After"} Prayer';
                          return Text(
                              'Prayer Time: ${show(time.subtract(Duration(minutes: offset)))}\n'
                              'Reminder $shift\n'
                              'Reminder Time: ${show(time)}\n'
                              'Reminder: $when');
                        }),
                        value: enabled,
                        onChanged: (val) {
                          final map = Map<PrayerKey, bool>.from(s.alarmsEnabled);
                          map[key] = val;
                          p.updateSettings(s.copyWith(alarmsEnabled: map));
                        },
                      ),
                      Slider(
                        value: offset.toDouble(),
                        min: -90,
                        max: 90,
                        divisions: 180,
                        label: '${offset >= 0 ? "+$offset" : "$offset"} min',
                        activeColor: AppTheme.emerald,
                        onChanged: (v) {
                          final map = Map<PrayerKey, int>.from(s.offsets);
                          map[key] = v.round();
                          p.updateSettings(s.copyWith(offsets: map),
                              refetch: true);
                        },
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _permRow(String label, bool ok) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            ok ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
            size: 16,
            color: ok ? AppTheme.emerald : AppTheme.gold,
          ),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}
