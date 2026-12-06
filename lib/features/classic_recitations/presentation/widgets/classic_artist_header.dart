import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_recitations_cubit.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_recitations_state.dart';

// The chosen sheikh's name in gold, how many recordings and hours the section holds, and a play-all button.
class ClassicArtistHeader extends StatelessWidget {
  final ClassicRecitationsSuccess state;

  // Creates the header.
  const ClassicArtistHeader({super.key, required this.state});

  // Returns the total listening time of the shown recordings as a translated phrase, or null when unknown.
  static String? totalTime(BuildContext context, ClassicRecitationsSuccess state) {
    final seconds = state.tracks.fold<int>(0, (sum, t) => sum + t.seconds);
    if (seconds <= 0) return null;
    if (seconds >= 3600) {
      return TextManager.classicsHours.tr(context: context, args: [localizedDigits(context, (seconds / 3600).round())]);
    }
    return TextManager.classicsMinutes.tr(context: context, args: [localizedDigits(context, (seconds / 60).ceil())]);
  }

  // Builds the name and details beside the play-all button.
  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final count =
        TextManager.classicsTrackCount.tr(context: context, args: [localizedDigits(context, state.tracks.length)]);
    final time = totalTime(context, state);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                text: TextManager.classicsSheikh,
                style: getMediumStyle(context: context, fontSize: 12.sp, color: ColorsManager.secondry),
              ),
              CustomText(
                text: state.reciter.name(isArabic),
                translate: false,
                maxLines: 1,
                style: getBoldStyle(
                  context: context,
                  fontSize: 26.sp,
                  color: ColorsManager.white,
                  fontFamily: FontManager.heading,
                  height: 1.4,
                ),
              ),
              CustomText(
                text: time == null ? count : '$count  ·  $time',
                translate: false,
                style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.mutedOnDark),
              ),
            ],
          ),
        ),
        horizontalSpace(12.w),
        _PlayAllButton(
          onTap: () => ClassicRecitationsCubit.get(context).playAt(
            0,
            album: TextManager.classicsTitle.tr(context: context),
            artist: '${TextManager.classicsSheikh.tr(context: context)} ${state.reciter.name(isArabic)}',
            isArabic: isArabic,
          ),
        ),
      ],
    );
  }
}

// Gold pill that plays the shown list from its first recording.
class _PlayAllButton extends StatelessWidget {
  final VoidCallback onTap;

  // Creates the button.
  const _PlayAllButton({required this.onTap});

  // Builds the play icon and label.
  @override
  Widget build(BuildContext context) {
    return Material(
      color: ColorsManager.secondry,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(AppIcons.play, size: 16.r, color: ColorsManager.primaryMiddle),
              horizontalSpace(6.w),
              CustomText(
                text: TextManager.classicsPlayAll,
                style: getBoldStyle(context: context, fontSize: 13.sp, color: ColorsManager.primaryMiddle),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
