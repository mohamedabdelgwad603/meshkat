import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/core/utills/widgets/manuscript_card.dart';

// Vellum card used across the Fajr initiative and other content screens, drawn as a framed manuscript panel.
class FajrPatternCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  // Creates the card around the given child.
  const FajrPatternCard({super.key, required this.child, this.padding});

  // Builds the shared manuscript card.
  @override
  Widget build(BuildContext context) => ManuscriptCard(padding: padding ?? EdgeInsets.all(16.r), child: child);
}
