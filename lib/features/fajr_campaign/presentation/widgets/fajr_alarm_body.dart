import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_alarm_cubit.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_alarm_state.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_dawn_painter.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/hold_to_confirm_button.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_labels.dart';

// Alarm page over the dawn scene: the time, the title, a verse as text only and the hold-to-dismiss button; back is blocked.
class FajrAlarmBody extends StatelessWidget {
  // Creates the body.
  const FajrAlarmBody({super.key});

  // Builds the page and closes it once the alarm is dismissed.
  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    return PopScope(
      canPop: false,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: ColorsManager.nightSky,
          body: FajrDawnBackground(
            skyline: 0.66,
            mosqueScale: 0.85,
            child: SafeArea(
              child: BlocConsumer<FajrAlarmCubit, FajrAlarmState>(
                listenWhen: (_, b) => b is FajrAlarmSuccess && b.dismissed,
                listener: (context, _) => context.pop(),
                builder: (context, state) {
                  final verse = state is FajrAlarmSuccess ? state.verse : null;
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 24.h),
                    child: Column(
                      children: [
                        verticalSpace(24.h),
                        CustomText(
                          text: formatPrayerTime(context, DateTime.now()),
                          translate: false,
                          style: getBoldStyle(context: context, fontSize: 44.sp, color: ColorsManager.white),
                        ),
                        CustomText(
                          text: TextManager.fajrNotifAlarmTitle,
                          style: getSemiBoldStyle(context: context, fontSize: 18.sp, color: ColorsManager.secondry),
                        ),
                        const Spacer(),
                        if (verse != null) ...[
                          CustomText(
                            text: verse.text,
                            translate: false,
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: getRegularStyle(
                              context: context,
                              fontSize: 22.sp,
                              height: 2,
                              color: ColorsManager.white,
                              fontFamily: FontManager.quran,
                            ),
                          ),
                          verticalSpace(6.h),
                          CustomText(
                            text: localizedDigits(context, verse.source(isArabic)),
                            translate: false,
                            style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.mutedOnDark),
                          ),
                        ],
                        const Spacer(),
                        HoldToConfirmButton(
                          label: TextManager.fajrHoldToWake,
                          hint: TextManager.fajrHoldHint,
                          onConfirmed: FajrAlarmCubit.get(context).dismiss,
                        ),
                        verticalSpace(24.h),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
