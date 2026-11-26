import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/features/adhkar/data/requests_params/adhkar_params.dart';
import 'package:mishkat/features/adhkar/presentation/widgets/adhkar_body.dart';
import 'package:mishkat/features/adhkar/presentation/widgets/adhkar_home_tile.dart';

// Two home cards side by side: morning and evening adhkar, and sleep adhkar.
class AdhkarHomeRow extends StatelessWidget {
  // Creates the row.
  const AdhkarHomeRow({super.key});

  // Builds the two cards; the day card shows the morning or evening scene depending on the time.
  @override
  Widget build(BuildContext context) {
    final period = AdhkarBody.periodNow();
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          Expanded(
            child: AdhkarHomeTile(
              kind: period,
              icon: period == AdhkarKind.morning ? AppIcons.sun : AppIcons.moon,
              title: TextManager.adhkarTitle,
              hint: TextManager.adhkarHomeDayHint,
              onTap: () => context.pushNamed(PageName.adhkar),
            ),
          ),
          horizontalSpace(12.w),
          Expanded(
            child: AdhkarHomeTile(
              kind: AdhkarKind.sleep,
              icon: AppIcons.bed,
              title: TextManager.adhkarSleepTitle,
              hint: TextManager.adhkarHomeSleepHint,
              onTap: () => context.pushNamed(PageName.sleepAdhkar),
            ),
          ),
        ],
      ),
    );
  }
}
