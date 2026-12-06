import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_recitations_cubit.dart';
import 'package:mishkat/features/classic_recitations/presentation/widgets/classic_time_text.dart';

// Slim seek bar of the playing recording with the elapsed and total time; it reads left to right like a timeline.
class ClassicSeekBar extends StatelessWidget {
  // Creates the bar.
  const ClassicSeekBar({super.key});

  // Builds the slider and the two times from the player's streams.
  @override
  Widget build(BuildContext context) {
    final cubit = ClassicRecitationsCubit.get(context);
    final timeStyle = getRegularStyle(context: context, fontSize: 11.sp, color: ColorsManager.mutedOnDark);
    return StreamBuilder<Duration?>(
      stream: cubit.durationStream,
      builder: (context, durationSnap) {
        final total = durationSnap.data ?? Duration.zero;
        return StreamBuilder<Duration>(
          stream: cubit.positionStream,
          builder: (context, positionSnap) {
            final position = positionSnap.data ?? Duration.zero;
            final max = total.inMilliseconds.toDouble();
            final value = max <= 0 ? 0.0 : position.inMilliseconds.clamp(0, total.inMilliseconds).toDouble();
            return Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                children: [
                  ClassicTimeText(duration: position, style: timeStyle),
                  horizontalSpace(8.w),
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 2.h,
                        activeTrackColor: ColorsManager.secondry,
                        inactiveTrackColor: ColorsManager.whiteBorder,
                        thumbColor: ColorsManager.secondry,
                        overlayShape: SliderComponentShape.noOverlay,
                        thumbShape: RoundSliderThumbShape(enabledThumbRadius: 5.r),
                      ),
                      child: Slider(
                        value: value,
                        max: max <= 0 ? 1 : max,
                        onChanged: max <= 0 ? null : (v) => cubit.seek(Duration(milliseconds: v.round())),
                      ),
                    ),
                  ),
                  horizontalSpace(8.w),
                  ClassicTimeText(duration: total, style: timeStyle),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
