import 'package:flutter/material.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/core/services/notifications/local_notifications_service.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/features/fajr_campaign/data/models/alarm_payload_model.dart';

// Opens the alarm screen once when the app was launched by tapping a Fajr alarm notification.
class FajrAlarmLauncher extends StatefulWidget {
  final Widget child;

  // Creates the launcher around the main layout.
  const FajrAlarmLauncher({super.key, required this.child});

  // Creates the launcher state.
  @override
  State<FajrAlarmLauncher> createState() => _FajrAlarmLauncherState();
}

// Checks the launch notification after the first frame, only once per app run.
class _FajrAlarmLauncherState extends State<FajrAlarmLauncher> {
  static bool _handled = false;

  // Schedules the launch check.
  @override
  void initState() {
    super.initState();
    if (!_handled) WidgetsBinding.instance.addPostFrameCallback((_) => _openIfLaunchedByAlarm());
  }

  // Pushes the alarm screen when the launch notification was a Fajr alarm.
  Future<void> _openIfLaunchedByAlarm() async {
    _handled = true;
    final tap = await getIt<LocalNotificationsService>().launchTap();
    if (!mounted || tap == null || tap.actionId != null || AlarmPayloadModel.decode(tap.payload) == null) return;
    context.pushNamed(PageName.fajrAlarm, arguments: tap.payload);
  }

  // Shows the main layout unchanged.
  @override
  Widget build(BuildContext context) => widget.child;
}
