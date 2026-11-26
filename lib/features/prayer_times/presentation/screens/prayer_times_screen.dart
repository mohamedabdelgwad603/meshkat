import 'package:flutter/material.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_times_body.dart';

// Today's five prayers with the next one and a live countdown; uses the app-wide prayer-times cubit.
class PrayerTimesScreen extends StatelessWidget {
  // Creates the screen.
  const PrayerTimesScreen({super.key});

  // Builds the body.
  @override
  Widget build(BuildContext context) => const PrayerTimesBody();
}
