import 'package:flutter/material.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_campaign_body.dart';

// «مبادرة الفجر»: streak, marking Fajr, the 40-day challenge, monthly stats and sharing; uses the app-wide cubits.
class FajrCampaignScreen extends StatelessWidget {
  // Creates the screen.
  const FajrCampaignScreen({super.key});

  // Builds the body.
  @override
  Widget build(BuildContext context) => const FajrCampaignBody();
}
