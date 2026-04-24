import 'package:flutter/material.dart';
import '../utils/notification_service.dart';

class SettingsScreen extends StatefulWidget {
  // 1. Define the variables this screen expects to receive
  final ThemeMode currentThemeMode;
  final Function(ThemeMode) onThemeChanged;

  const SettingsScreen({
    super.key,
    required this.currentThemeMode,
    required this.onThemeChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _reminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final service = NotificationService.instance;
    final enabled = await service.isReminderEnabled();
    final time = await service.getReminderTime();
    setState(() {
      _reminderEnabled = enabled;
      _reminderTime = TimeOfDay(hour: time.hour, minute: time.minute);
    });
  }

  void _toggleReminder(bool enabled) async {
    if (enabled) {
      final granted = await NotificationService.instance.requestPermissions();
      if (!granted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Notification permission denied')),
          );
        }
        return;
      }
    }

    if (!mounted) return;
    setState(() => _reminderEnabled = enabled);

    if (enabled) {
      await NotificationService.instance.scheduleReminder(
        _reminderTime.hour,
        _reminderTime.minute,
      );
    } else {
      await NotificationService.instance.cancelReminder();
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );

    if (picked != null) {
      setState(() => _reminderTime = picked);
      if (_reminderEnabled) {
        await NotificationService.instance.scheduleReminder(picked.hour, picked.minute);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: colorScheme.primary,
        title: const Text('Settings', style: TextStyle(color: Colors.white),),
      ),
      body: Container(
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colorScheme.primary,
              colorScheme.primaryContainer,
            ],
          ),
        ),
        child: ListView(
          children: [
            // --- APPEARANCE / THEME SECTION ---
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Theme',
                    style: TextStyle(
                      color: colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode),
                          label: Text('Light'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode),
                          label: Text('Dark'),
                        ),

                      ],
                      // Accessing variable from the Widget class above via 'widget.'
                      selected: {widget.currentThemeMode},
                      onSelectionChanged: (Set<ThemeMode> newSelection) {
                        widget.onThemeChanged(newSelection.first);
                      },
                      style: SegmentedButton.styleFrom(
                        selectedBackgroundColor: colorScheme.onPrimary,
                        selectedForegroundColor: colorScheme.primary,

                        side: BorderSide(color: colorScheme.onPrimary.withOpacity(0.3)),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(color: Colors.white24, indent: 16, endIndent: 16),

            // --- NOTIFICATION SECTION ---
            SwitchListTile(
              activeColor: colorScheme.onPrimary,
              activeTrackColor: colorScheme.onPrimary.withOpacity(0.3),
              inactiveThumbColor: colorScheme.onPrimary.withOpacity(0.6),
              inactiveTrackColor: colorScheme.onPrimary.withOpacity(0.1),
              trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
              value: _reminderEnabled,
              onChanged: _toggleReminder,
              title: Text(
                'Daily Reminder',
                style: TextStyle(color: colorScheme.onPrimary, fontSize: 20),
              ),
              subtitle: Text(
                _reminderEnabled
                    ? 'Scheduled for ${_reminderTime.format(context)}'
                    : 'Off',
                style: TextStyle(color: colorScheme.onPrimary.withOpacity(0.7)),
              ),
            ),
            if (_reminderEnabled)
              ListTile(
                title: Text(
                  'Change Reminder Time',
                  style: TextStyle(color: colorScheme.onPrimary),
                ),
                trailing: Text(
                  _reminderTime.format(context),
                  style: TextStyle(
                    color: colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onTap: _pickTime,
              ),

            // --- TEST BUTTON SECTION ---
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await NotificationService.instance.showInstantNotification();
                    },
                    icon: const Icon(Icons.notifications_active),
                    label: const Text('Send Test Notification'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.secondaryContainer,
                      foregroundColor: colorScheme.onSecondaryContainer,
                      elevation: 0,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}