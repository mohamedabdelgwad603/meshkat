import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/core/utills/widgets/feature_card_frame.dart';
import 'package:mishkat/features/quran_radio/presentation/cubit/quran_radio_cubit.dart';
import 'package:mishkat/features/quran_radio/presentation/cubit/quran_radio_state.dart';
import 'package:mishkat/features/quran_radio/presentation/widgets/quran_radio_backdrop_painter.dart';
import 'package:mishkat/features/quran_radio/presentation/widgets/quran_radio_player.dart';

// Home card for the live Quran radio: opens its page, and its round button starts or stops the broadcast in place.
class QuranRadioHomeCard extends StatelessWidget {
  // Creates the card.
  const QuranRadioHomeCard({super.key});

  // Builds the station's icon, name and description beside the play button.
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: FeatureCardFrame(
        onTap: () => context.pushNamed(PageName.quranRadio),
        background: QuranRadioBackdropPainter(
          glowAt: const AlignmentDirectional(0.9, 0).resolve(Directionality.of(context)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Row(
            children: [
              Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ColorsManager.whiteOverlay,
                  border: Border.all(color: ColorsManager.goldBorder),
                ),
                child: Icon(AppIcons.broadcast, color: ColorsManager.secondry, size: 22.r),
              ),
              horizontalSpace(14.w),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: TextManager.radioTitle,
                      maxLines: 1,
                      style: getBoldStyle(
                        context: context,
                        fontSize: 17.sp,
                        color: ColorsManager.secondry,
                        fontFamily: FontManager.heading,
                      ),
                    ),
                    verticalSpace(2.h),
                    CustomText(
                      text: TextManager.radioHomeHint,
                      maxLines: 2,
                      style: getRegularStyle(
                          context: context, fontSize: 12.sp, color: ColorsManager.mutedOnDark, height: 1.5),
                    ),
                  ],
                ),
              ),
              horizontalSpace(10.w),
              const _CardPlayButton(),
            ],
          ),
        ),
      ),
    );
  }
}

// Round gold button on the card that starts or stops the broadcast without opening its page.
class _CardPlayButton extends StatelessWidget {
  // Creates the button.
  const _CardPlayButton();

  // Builds the button from the shared radio state.
  @override
  Widget build(BuildContext context) {
    final cubit = getIt<QuranRadioCubit>();
    return BlocBuilder<QuranRadioCubit, QuranRadioState>(
      bloc: cubit,
      builder: (context, state) {
        final connecting = state is QuranRadioLoading || (state is QuranRadioSuccess && state.isBuffering);
        return Material(
          color: ColorsManager.secondry,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => QuranRadioPlayer.toggle(context, cubit),
            child: SizedBox.square(
              dimension: 44.r,
              child: connecting
                  ? Padding(
                      padding: EdgeInsets.all(13.r),
                      child: const CircularProgressIndicator(strokeWidth: 2, color: ColorsManager.primaryMiddle),
                    )
                  : Icon(
                      cubit.isOn ? AppIcons.stop : AppIcons.play,
                      color: ColorsManager.primaryMiddle,
                      size: 20.r,
                      semanticLabel: (cubit.isOn ? TextManager.radioStop : TextManager.radioPlay).tr(context: context),
                    ),
            ),
          ),
        );
      },
    );
  }
}
