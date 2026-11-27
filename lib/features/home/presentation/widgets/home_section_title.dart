import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/core/utills/widgets/cartouche_title.dart';

// Title above a group of home cards, set in a mushaf-style cartouche.
class HomeSectionTitle extends StatelessWidget {
  final String title;

  // Creates the title for the given translation key.
  const HomeSectionTitle({super.key, required this.title});

  // Builds the cartouche with the page's side margins.
  @override
  Widget build(BuildContext context) {
    return Padding(padding: EdgeInsets.symmetric(horizontal: 20.w), child: CartoucheTitle(title: title));
  }
}
