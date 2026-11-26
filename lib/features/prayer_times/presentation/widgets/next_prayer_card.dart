import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:mishkat/features/prayer_times/presentation/cubit/prayer_times_state.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/next_prayer_background.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_labels.dart';

// Green card with the next prayer, its time and a countdown that ticks every second, framed by a mihrab arch and lanterns.
class NextPrayerCard extends StatefulWidget {
  final PrayerTimesData data;

  // Creates the card for the given prayer times.
  const NextPrayerCard({super.key, required this.data});

  // Creates the card state.
  @override
  State<NextPrayerCard> createState() => _NextPrayerCardState();
}

// Holds the one-second ticker.
class _NextPrayerCardState extends State<NextPrayerCard> {
  Timer? _ticker;
  bool _refreshRequested = false;

  // Starts ticking.
  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  // Stops ticking.
  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  // Redraws the countdown and asks for fresh times once the day's prayers have all passed.
  void _tick() {
    if (!mounted) return;
    final (_, time) = widget.data.nextPrayer(DateTime.now());
    if (time.isBefore(DateTime.now()) && !_refreshRequested) {
      _refreshRequested = true;
      PrayerTimesCubit.get(context).refresh();
    }
    setState(() {});
  }

  // Lets a new day's data request a refresh again.
  @override
  void didUpdateWidget(NextPrayerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) _refreshRequested = false;
  }

  // Builds the card.
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final (prayer, time) = widget.data.nextPrayer(now);
    final radius = BorderRadius.circular(24.r);
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: ColorsManager.goldBorder, width: 0.8),
        boxShadow: [BoxShadow(color: ColorsManager.shadow, blurRadius: 18.r, offset: Offset(0, 6.h))],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: NextPrayerBackground(
          child: Padding(
            padding: EdgeInsets.fromLTRB(18.r, 24.r, 18.r, 20.r),
            child: Column(
              children: [
                CustomText(
                  text: TextManager.nextPrayer,
                  style: getMediumStyle(context: context, fontSize: 13.sp, color: ColorsManager.mutedOnDark),
                ),
                verticalSpace(4.h),
                CustomText(
                  text: prayerNameKey(prayer),
                  style: getBoldStyle(
                    context: context,
                    fontSize: 26.sp,
                    color: ColorsManager.secondry,
                    fontFamily: FontManager.heading,
                  ),
                ),
                CustomText(
                  text: formatPrayerTime(context, time),
                  translate: false,
                  style: getSemiBoldStyle(context: context, fontSize: 16.sp, color: ColorsManager.white),
                ),
                verticalSpace(10.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                  decoration:
                      BoxDecoration(color: ColorsManager.whiteOverlay, borderRadius: BorderRadius.circular(14.r)),
                  child: CustomText(
                    text: TextManager.prayerRemaining,
                    args: [formatCountdown(context, time.difference(now))],
                    style: getSemiBoldStyle(context: context, fontSize: 15.sp, color: ColorsManager.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
