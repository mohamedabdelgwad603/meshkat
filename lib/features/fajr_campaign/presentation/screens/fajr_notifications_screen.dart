import 'package:flutter/material.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_notifications_body.dart';

// «مبادرة الفجر – التنبيهات»: the master switch and one switch per notification type; uses the app-wide cubit.
class FajrNotificationsScreen extends StatelessWidget {
  // Creates the screen.
  const FajrNotificationsScreen({super.key});

  // Builds the body.
  @override
  Widget build(BuildContext context) => const FajrNotificationsBody();
}
