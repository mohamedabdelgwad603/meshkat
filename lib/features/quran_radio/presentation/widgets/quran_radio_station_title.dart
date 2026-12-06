import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/quran_radio/presentation/cubit/quran_radio_cubit.dart';
import 'package:mishkat/features/quran_radio/presentation/cubit/quran_radio_state.dart';
import 'package:mishkat/features/quran_radio/presentation/widgets/quran_radio_live_badge.dart';

// The live badge, the station's name and what it broadcasts.
class QuranRadioStationTitle extends StatelessWidget {
  // Creates the title block.
  const QuranRadioStationTitle({super.key});

  // Builds the badge over the name and the description.
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 28.w),
      child: Column(
        children: [
          BlocBuilder<QuranRadioCubit, QuranRadioState>(
            buildWhen: (a, b) => _onAir(a) != _onAir(b),
            builder: (context, state) => QuranRadioLiveBadge(onAir: _onAir(state)),
          ),
          verticalSpace(18.h),
          CustomText(
            text: TextManager.radioTitle,
            textAlign: TextAlign.center,
            style: getBoldStyle(
              context: context,
              fontSize: 30.sp,
              color: ColorsManager.white,
              fontFamily: FontManager.heading,
              height: 1.4,
            ),
          ),
          verticalSpace(8.h),
          CustomText(
            text: TextManager.radioAbout,
            textAlign: TextAlign.center,
            style: getRegularStyle(context: context, fontSize: 14.sp, color: ColorsManager.mutedOnDark, height: 1.6),
          ),
        ],
      ),
    );
  }

  // Tells whether the broadcast is sounding right now.
  static bool _onAir(QuranRadioState state) => state is QuranRadioSuccess && state.isPlaying && !state.isBuffering;
}
