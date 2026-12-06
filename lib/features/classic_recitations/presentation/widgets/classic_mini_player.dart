import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_recitations_cubit.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_recitations_state.dart';
import 'package:mishkat/features/classic_recitations/presentation/widgets/classic_artist_avatar.dart';
import 'package:mishkat/features/classic_recitations/presentation/widgets/classic_seek_bar.dart';

// Player docked at the bottom: the seek bar, then the sheikh's badge, the recording's title and the controls.
class ClassicMiniPlayer extends StatelessWidget {
  final ClassicRecitationsSuccess state;

  // Creates the player.
  const ClassicMiniPlayer({super.key, required this.state});

  // Builds the panel.
  @override
  Widget build(BuildContext context) {
    final cubit = ClassicRecitationsCubit.get(context);
    final isArabic = context.locale.languageCode == 'ar';
    final reciter = state.currentReciter;
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 6.h, 8.w, 10.h + MediaQuery.paddingOf(context).bottom),
      decoration: const BoxDecoration(
        color: ColorsManager.nightSky,
        border: Border(top: BorderSide(color: ColorsManager.goldBorder, width: 0.8)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(padding: EdgeInsetsDirectional.only(end: 8.w), child: const ClassicSeekBar()),
          Row(
            children: [
              if (reciter != null) ...[
                ClassicArtistAvatar.small(name: reciter.name(isArabic)),
                horizontalSpace(12.w),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: state.current!.title(isArabic),
                      translate: false,
                      maxLines: 1,
                      style: getSemiBoldStyle(context: context, fontSize: 14.sp, color: ColorsManager.white),
                    ),
                    if (reciter != null)
                      CustomText(
                        text: '${TextManager.classicsSheikh.tr(context: context)} ${reciter.name(isArabic)}',
                        translate: false,
                        maxLines: 1,
                        style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.mutedOnDark),
                      ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => cubit.skip(-1),
                icon: Icon(AppIcons.skipPrevious, color: ColorsManager.mutedOnDark, size: 20.r),
                tooltip: TextManager.prevAyah.tr(context: context),
              ),
              _PlayButton(state: state, onTap: cubit.togglePlay),
              IconButton(
                onPressed: () => cubit.skip(1),
                icon: Icon(AppIcons.skipNext, color: ColorsManager.mutedOnDark, size: 20.r),
                tooltip: TextManager.nextAyah.tr(context: context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Round play and pause button, showing a spinner while the recording loads.
class _PlayButton extends StatelessWidget {
  final ClassicRecitationsSuccess state;
  final VoidCallback onTap;

  // Creates the button.
  const _PlayButton({required this.state, required this.onTap});

  // Builds the circle and its icon.
  @override
  Widget build(BuildContext context) {
    return Material(
      color: ColorsManager.secondry,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox.square(
          dimension: 44.r,
          child: state.isBuffering
              ? Padding(
                  padding: EdgeInsets.all(13.r),
                  child: const CircularProgressIndicator(strokeWidth: 2, color: ColorsManager.primaryMiddle),
                )
              : Icon(state.isPlaying ? AppIcons.pause : AppIcons.play, color: ColorsManager.primaryMiddle, size: 20.r),
        ),
      ),
    );
  }
}
