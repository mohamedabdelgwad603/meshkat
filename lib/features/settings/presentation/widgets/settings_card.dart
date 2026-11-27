import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/core/utills/widgets/manuscript_card.dart';

// Framed vellum card that groups one setting.
class SettingsCard extends StatelessWidget {
  final Widget child;

  // Creates the card around the given child.
  const SettingsCard({super.key, required this.child});

  // Builds the shared manuscript card.
  @override
  Widget build(BuildContext context) => ManuscriptCard(padding: EdgeInsets.all(16.r), child: child);
}
