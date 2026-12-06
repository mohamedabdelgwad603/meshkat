import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/features/calendar/data/requests_params/ramadan_reminders_params.dart';
import 'package:mishkat/features/calendar/presentation/cubit/ramadan_countdown_cubit.dart';
import 'package:mishkat/features/reminders/presentation/cubit/reminders_cubit.dart';
import 'package:mishkat/features/reminders/presentation/cubit/reminders_state.dart';

// Keeps the daily «days left until Ramadan» notifications scheduled: on launch, on resume, on a language change and when notifications are switched.
class RamadanRemindersScheduler extends StatefulWidget {
  final Widget child;

  // Creates the scheduler around the app content.
  const RamadanRemindersScheduler({super.key, required this.child});

  // Creates the scheduler state.
  @override
  State<RamadanRemindersScheduler> createState() => _RamadanRemindersSchedulerState();
}

// Holds the countdown cubit and the last language scheduled for.
class _RamadanRemindersSchedulerState extends State<RamadanRemindersScheduler> {
  final RamadanCountdownCubit _cubit = getIt<RamadanCountdownCubit>();
  AppLifecycleListener? _lifecycle;
  Locale? _locale;

  // Reschedules every time the app comes back to the foreground, so the days ahead stay filled.
  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _schedule);
  }

  // Schedules in the new language whenever it changes, including the first build.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (locale == _locale) return;
    _locale = locale;
    _schedule();
  }

  // Stops listening and closes the cubit.
  @override
  void dispose() {
    _lifecycle?.dispose();
    _cubit.close();
    super.dispose();
  }

  // Schedules the notifications with texts in the current language.
  void _schedule() {
    if (!mounted) return;
    _cubit.scheduleReminders(_params());
  }

  // Builds the translated title and one body per number of days left, with the right plural and digits.
  RamadanRemindersParams _params() => RamadanRemindersParams(
        title: TextManager.ramadanNotifTitle.tr(context: context),
        bodies: {
          for (var n = 1; n <= RamadanRemindersParams.maxDays; n++)
            n: TextManager.ramadanNotifBody.plural(n, context: context, args: [localizedDigits(context, n)]),
        },
      );

  // Reschedules when the app-notifications switch changes, and shows the app content unchanged.
  @override
  Widget build(BuildContext context) {
    return BlocListener<RemindersCubit, RemindersState>(
      listenWhen: (a, b) => b is RemindersSuccess && (a is! RemindersSuccess || a.enabled != b.enabled),
      listener: (_, __) => _schedule(),
      child: widget.child,
    );
  }
}
