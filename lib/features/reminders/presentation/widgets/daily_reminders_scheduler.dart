import 'package:flutter/material.dart';
import 'package:mishkat/features/reminders/presentation/cubit/reminders_cubit.dart';
import 'package:mishkat/features/reminders/presentation/widgets/reminder_texts.dart';

// Schedules the daily reminders in the current language and reschedules them when the language changes.
class DailyRemindersScheduler extends StatefulWidget {
  final Widget child;

  // Creates the scheduler around the app content.
  const DailyRemindersScheduler({super.key, required this.child});

  // Creates the scheduler state.
  @override
  State<DailyRemindersScheduler> createState() => _DailyRemindersSchedulerState();
}

// Remembers the last scheduled language so reminders are only rescheduled on a real change.
class _DailyRemindersSchedulerState extends State<DailyRemindersScheduler> {
  Locale? _scheduledLocale;

  // Reschedules the reminders whenever the loaded translations switch to a new language.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (locale == _scheduledLocale) return;
    _scheduledLocale = locale;
    RemindersCubit.get(context).scheduleDailyReminders(buildReminderParams(context));
  }

  // Shows the app content unchanged.
  @override
  Widget build(BuildContext context) => widget.child;
}
