import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:mishkat/features/prayer_times/presentation/cubit/prayer_times_state.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_labels.dart';

// Strip at the foot of the home date card: the next prayer with a live countdown, or a button to turn location on.
class HomeNextPrayerStrip extends StatefulWidget {
  // Creates the strip.
  const HomeNextPrayerStrip({super.key});

  // Creates the strip state.
  @override
  State<HomeNextPrayerStrip> createState() => _HomeNextPrayerStripState();
}

// Asks for the location on the first launch and ticks the countdown every second.
class _HomeNextPrayerStripState extends State<HomeNextPrayerStrip> {
  Timer? _ticker;
  bool _refreshRequested = false;

  // Asks for the location once on the first launch and starts ticking.
  @override
  void initState() {
    super.initState();
    PrayerTimesCubit.get(context).askOnFirstLaunch();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  // Stops ticking.
  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  // Redraws the countdown and asks for fresh times once the shown prayer has passed.
  void _tick() {
    if (!mounted) return;
    final state = PrayerTimesCubit.get(context).state;
    if (state is! PrayerTimesSuccess) return;
    final now = DateTime.now();
    final (_, time) = state.data.nextPrayer(now);
    if (time.isBefore(now) && !_refreshRequested) {
      _refreshRequested = true;
      PrayerTimesCubit.get(context).refresh();
    }
    setState(() {});
  }

  // Builds the content for the current prayer-times state.
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PrayerTimesCubit, PrayerTimesState>(
      listener: (_, __) => _refreshRequested = false,
      builder: (context, state) {
        return switch (state) {
          PrayerTimesSuccess(:final data) => _NextPrayerContent(data: data),
          PrayerTimesNeedsLocation(:final message) => _LocateContent(message: message),
          PrayerTimesError(:final message) => _LocateContent(message: message),
          _ => const _LoadingContent(),
        };
      },
    );
  }
}

// Next prayer's name and time beside the gold countdown chip; tapping opens the prayer times page.
class _NextPrayerContent extends StatelessWidget {
  final PrayerTimesData data;

  // Creates the content for the given times.
  const _NextPrayerContent({required this.data});

  // Builds the row.
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final (prayer, time) = data.nextPrayer(now);
    return _StripFrame(
      onTap: () => context.pushNamed(PageName.prayerTimes),
      child: Row(
        children: [
          const _StripIcon(icon: AppIcons.mosque),
          horizontalSpace(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: TextManager.nextPrayer,
                  style: getMediumStyle(context: context, fontSize: 11.sp, color: ColorsManager.mutedOnDark),
                ),
                Row(
                  children: [
                    CustomText(
                      text: prayerNameKey(prayer),
                      style: getBoldStyle(
                        context: context,
                        fontSize: 16.sp,
                        color: ColorsManager.secondry,
                        fontFamily: FontManager.heading,
                      ),
                    ),
                    horizontalSpace(6.w),
                    Flexible(
                      child: CustomText(
                        text: formatPrayerTime(context, time),
                        translate: false,
                        maxLines: 1,
                        style: getSemiBoldStyle(context: context, fontSize: 13.sp, color: ColorsManager.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          horizontalSpace(8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: ColorsManager.goldOverlay,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: ColorsManager.goldBorder, width: 0.8),
            ),
            child: CustomText(
              text: TextManager.prayerRemaining,
              args: [formatCountdown(context, time.difference(now))],
              style: getSemiBoldStyle(context: context, fontSize: 13.sp, color: ColorsManager.secondry),
            ),
          ),
        ],
      ),
    );
  }
}

// Invitation to turn location on, or the reason the last try failed, with the button that fixes it.
class _LocateContent extends StatelessWidget {
  final String? message;

  // Creates the content with an optional failure message key.
  const _LocateContent({this.message});

  // Builds the row.
  @override
  Widget build(BuildContext context) {
    final cubit = PrayerTimesCubit.get(context);
    return _StripFrame(
      onTap: () => context.pushNamed(PageName.prayerTimes),
      child: Row(
        children: [
          const _StripIcon(icon: AppIcons.myLocation),
          horizontalSpace(10.w),
          Expanded(
            child: CustomText(
              text: message ?? TextManager.homeNextPrayerLocate,
              maxLines: 3,
              style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.mutedOnDark, height: 1.4),
            ),
          ),
          horizontalSpace(8.w),
          Material(
            color: ColorsManager.secondry,
            shape: const StadiumBorder(),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: cubit.enableLocation,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                child: CustomText(
                  text: message == TextManager.locationDenied
                      ? TextManager.openDeviceSettings
                      : TextManager.turnOnLocation,
                  style: getBoldStyle(context: context, fontSize: 12.sp, color: ColorsManager.primaryMiddle),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Placeholder row while the location or the times are being worked out.
class _LoadingContent extends StatelessWidget {
  // Creates the placeholder.
  const _LoadingContent();

  // Builds the icon, label and a small spinner.
  @override
  Widget build(BuildContext context) {
    return _StripFrame(
      child: Row(
        children: [
          const _StripIcon(icon: AppIcons.mosque),
          horizontalSpace(10.w),
          Expanded(
            child: CustomText(
              text: TextManager.nextPrayer,
              style: getMediumStyle(context: context, fontSize: 12.sp, color: ColorsManager.mutedOnDark),
            ),
          ),
          SizedBox.square(
            dimension: 16.r,
            child: const CircularProgressIndicator(strokeWidth: 2, color: ColorsManager.secondry),
          ),
        ],
      ),
    );
  }
}

// Hairline above and padding around the strip's content, tappable when given an action.
class _StripFrame extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  // Creates the frame.
  const _StripFrame({required this.child, this.onTap});

  // Builds the divider and the padded content.
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: ColorsManager.whiteBorder))),
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 14.h),
        child: child,
      ),
    );
  }
}

// Small round gold-outlined icon at the start of the strip.
class _StripIcon extends StatelessWidget {
  final IconData icon;

  // Creates the icon.
  const _StripIcon({required this.icon});

  // Builds the circle and icon.
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34.r,
      height: 34.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ColorsManager.whiteOverlay,
        border: Border.all(color: ColorsManager.goldBorder),
      ),
      child: Icon(icon, size: 18.r, color: ColorsManager.secondry),
    );
  }
}
