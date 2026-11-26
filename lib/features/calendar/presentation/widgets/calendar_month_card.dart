import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/features/calendar/data/models/calendar_month_model.dart';
import 'package:mishkat/features/calendar/presentation/widgets/calendar_month_grid.dart';
import 'package:mishkat/features/calendar/presentation/widgets/calendar_month_header.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_pattern_card.dart';

// Patterned card holding the month header and its grid.
class CalendarMonthCard extends StatelessWidget {
  final CalendarMonthModel month;
  final int weekStart;
  final ValueChanged<int> onMove;

  // Creates the card.
  const CalendarMonthCard({super.key, required this.month, required this.weekStart, required this.onMove});

  // Builds the header above the grid.
  @override
  Widget build(BuildContext context) {
    return FajrPatternCard(
      padding: EdgeInsets.fromLTRB(10.w, 14.h, 10.w, 10.h),
      child: Column(
        children: [
          CalendarMonthHeader(month: month, onMove: onMove),
          verticalSpace(12.h),
          CalendarMonthGrid(month: month, weekStart: weekStart),
        ],
      ),
    );
  }
}
