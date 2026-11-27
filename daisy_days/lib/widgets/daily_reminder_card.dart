import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_theme.dart';
import '../services/reminder_service.dart';

class DailyReminderCard extends StatefulWidget {
  const DailyReminderCard({super.key});

  @override
  State<DailyReminderCard> createState() => _DailyReminderCardState();
}

class _DailyReminderCardState extends State<DailyReminderCard> {
  static const String _enabledKey = 'daily_reminder_enabled';
  static const String _hourKey = 'daily_reminder_hour';
  static const String _minuteKey = 'daily_reminder_minute';

  bool _enabled = false;
  bool _loading = true;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _loadSettings() async {
    final preferences = await SharedPreferences.getInstance();

    final enabled = preferences.getBool(_enabledKey) ?? false;
    final hour = preferences.getInt(_hourKey) ?? 20;
    final minute = preferences.getInt(_minuteKey) ?? 0;

    if (!mounted) return;

    setState(() {
      _enabled = enabled;
      _reminderTime = TimeOfDay(hour: hour, minute: minute);
      _loading = false;
    });

    if (enabled) {
      try {
        await ReminderService.scheduleDailyReminder(hour: hour, minute: minute);
      } catch (_) {
        await preferences.setBool(_enabledKey, false);
        if (!mounted) return;
        setState(() => _enabled = false);
      }
    }
  }

  Future<void> _toggleReminder(bool value) async {
    final preferences = await SharedPreferences.getInstance();

    if (value) {
      if (!ReminderService.isSupported) {
        _showMessage('Daily reminders are available on Android devices.');
        return;
      }

      try {
        final permissionGranted = await ReminderService.requestPermission();

        if (!permissionGranted) {
          _showMessage('Please allow notifications to enable reminders.');
          return;
        }

        await ReminderService.scheduleDailyReminder(
          hour: _reminderTime.hour,
          minute: _reminderTime.minute,
        );

        await preferences.setBool(_enabledKey, true);

        if (!mounted) return;
        setState(() => _enabled = true);
        _showMessage('Daily reminder turned on 🌷');
      } catch (error) {
        _showMessage('Could not enable reminder: $error');
      }
    } else {
      try {
        await ReminderService.cancelReminder();
        await preferences.setBool(_enabledKey, false);

        if (!mounted) return;
        setState(() => _enabled = false);
        _showMessage('Daily reminder turned off.');
      } catch (error) {
        _showMessage('Could not turn off reminder: $error');
      }
    }
  }

  Future<void> _selectTime() async {
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );

    if (selectedTime == null) return;

    setState(() => _reminderTime = selectedTime);

    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_hourKey, selectedTime.hour);
    await preferences.setInt(_minuteKey, selectedTime.minute);

    if (_enabled) {
      try {
        await ReminderService.scheduleDailyReminder(
          hour: selectedTime.hour,
          minute: selectedTime.minute,
        );
        _showMessage('Reminder time updated 🌷');
      } catch (error) {
        _showMessage('Could not update reminder: $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.palePink,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.blushPink.withValues(alpha: 0.4)),
      ),
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.notifications_active_outlined,
                      color: AppTheme.deepRose,
                      size: 25,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Daily self-care reminder',
                        style: TextStyle(
                          color: AppTheme.deepRose,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Switch(
                      value: _enabled,
                      activeTrackColor: AppTheme.deepRose,
                      onChanged: _toggleReminder,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'A gentle reminder to pause and take care of yourself.',
                  style: TextStyle(color: AppTheme.softBrown, fontSize: 13),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      color: AppTheme.deepRose,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Reminder time: ${_reminderTime.format(context)}',
                      style: const TextStyle(
                        color: AppTheme.softBrown,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: _selectTime,
                      child: const Text(
                        'Change time',
                        style: TextStyle(color: AppTheme.deepRose),
                      ),
                    ),
                  ],
                ),
                if (_enabled)
                  const Text(
                    'Your daily reminder is on 🌷',
                    style: TextStyle(
                      color: AppTheme.deepRose,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
    );
  }
}