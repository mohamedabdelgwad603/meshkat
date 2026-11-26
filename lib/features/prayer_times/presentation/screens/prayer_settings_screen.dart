import 'package:flutter/material.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_settings_body.dart';

// Calculation method, Asr convention, high-latitude rule and per-prayer adjustments.
class PrayerSettingsScreen extends StatelessWidget {
  // Creates the screen.
  const PrayerSettingsScreen({super.key});

  // Builds the body.
  @override
  Widget build(BuildContext context) => const PrayerSettingsBody();
}
