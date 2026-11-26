import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/features/adhkar/data/requests_params/adhkar_params.dart';
import 'package:mishkat/features/adhkar/presentation/widgets/adhkar_list.dart';
import 'package:mishkat/features/adhkar/presentation/widgets/adhkar_state_view.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_times_top_bar.dart';

// Sleep adhkar page: title and the list of adhkar.
class SleepAdhkarBody extends StatelessWidget {
  // Creates the body.
  const SleepAdhkarBody({super.key});

  // Builds the title over the loaded list.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManager.greyBackground,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PrayerTimesTopBar(title: TextManager.adhkarSleepTitle),
            verticalSpace(4.h),
            Expanded(
                child: AdhkarStateView(
                    builder: (state) => AdhkarList(adhkar: state.of(AdhkarKind.sleep), kind: AdhkarKind.sleep))),
          ],
        ),
      ),
    );
  }
}
