import 'package:flutter/material.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/features/adhkar/data/requests_params/adhkar_params.dart';
import 'package:mishkat/features/adhkar/presentation/widgets/adhkar_list.dart';
import 'package:mishkat/features/adhkar/presentation/widgets/adhkar_state_view.dart';
import 'package:mishkat/features/adhkar/presentation/widgets/adhkar_tab_bar.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_times_top_bar.dart';

// Morning and evening adhkar page: title, the two tabs, and one list per tab; opens on the set suited to the time.
class AdhkarBody extends StatelessWidget {
  // The two sets shown as tabs, in tab order.
  static const List<AdhkarKind> tabs = [AdhkarKind.morning, AdhkarKind.evening];

  // Creates the body.
  const AdhkarBody({super.key});

  // Builds the tabs over the loaded adhkar.
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: tabs.length,
      initialIndex: tabs.indexOf(periodNow()),
      child: Scaffold(
        backgroundColor: ColorsManager.greyBackground,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PrayerTimesTopBar(title: TextManager.adhkarTitle),
              verticalSpace(4.h),
              const AdhkarTabBar(),
              verticalSpace(8.h),
              Expanded(
                child: AdhkarStateView(
                  builder: (state) => TabBarView(
                    children: [for (final kind in tabs) AdhkarList(adhkar: state.of(kind), kind: kind)],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Returns the morning set from 3 AM until 3 PM and the evening set otherwise.
  static AdhkarKind periodNow() {
    final hour = DateTime.now().hour;
    return hour >= 3 && hour < 15 ? AdhkarKind.morning : AdhkarKind.evening;
  }
}
