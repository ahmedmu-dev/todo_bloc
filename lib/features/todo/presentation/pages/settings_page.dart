import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/notification_settings.dart';
import '../bloc/notification_settings/notification_settings_bloc.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocConsumer<NotificationSettingsBloc, NotificationSettingsState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          final isLoading = state.status == NotificationSettingsStatus.loading;
          final settings = state.settings;
          final permissionDenied = state.permissionDenied;

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  'Notifications',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
              if (permissionDenied)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Text(
                    'Notifications are disabled in system settings.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              SwitchListTile(
                title: const Text('Daily reminders'),
                subtitle: const Text(
                  'Remind me to set tasks for tomorrow and about unfinished tasks',
                ),
                value: settings?.notificationsEnabled ?? false,
                onChanged: isLoading
                    ? null
                    : (value) => context.read<NotificationSettingsBloc>().add(
                        NotificationSettingsToggled(value),
                      ),
              ),
              ListTile(
                title: const Text('Reminder time'),
                subtitle: Text(
                  settings != null
                      ? _formatTime(settings.reminderTime)
                      : 'Not set',
                ),
                trailing: isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.schedule),
                onTap: isLoading
                    ? null
                    : () => _pickReminderTime(context, settings),
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatTime(ReminderTime t) {
    final h = t.hour;
    final m = t.minute;
    final period = h >= 12 ? 'PM' : 'AM';
    final hour12 = h > 12 ? h - 12 : (h == 0 ? 12 : h);
    return '$hour12:${m.toString().padLeft(2, '0')} $period';
  }

  Future<void> _pickReminderTime(
    BuildContext context,
    NotificationSettings? current,
  ) async {
    final bloc = context.read<NotificationSettingsBloc>();
    final time = await showTimePicker(
      context: context,
      initialTime: current != null
          ? TimeOfDay(
              hour: current.reminderTime.hour,
              minute: current.reminderTime.minute,
            )
          : const TimeOfDay(hour: 20, minute: 0),
    );
    if (time == null || !context.mounted) return;
    bloc.add(
      NotificationReminderTimeChanged(
        ReminderTime(hour: time.hour, minute: time.minute),
      ),
    );
  }
}
