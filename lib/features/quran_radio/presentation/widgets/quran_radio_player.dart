import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/quran_radio/presentation/cubit/quran_radio_cubit.dart';
import 'package:mishkat/features/quran_radio/presentation/cubit/quran_radio_state.dart';
import 'package:mishkat/features/quran_radio/presentation/widgets/quran_radio_play_button.dart';

// The large play button and the line under it saying whether the radio is off, connecting, playing or unreachable.
class QuranRadioPlayer extends StatelessWidget {
  // Creates the player.
  const QuranRadioPlayer({super.key});

  // Starts or stops the broadcast with the lock-screen texts in the current language.
  static void toggle(BuildContext context, QuranRadioCubit cubit) => cubit.toggle(
        title: TextManager.radioTitle.tr(context: context),
        artist: TextManager.radioLiveBroadcast.tr(context: context),
      );

  // Builds the button over its status line.
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuranRadioCubit, QuranRadioState>(
      builder: (context, state) {
        final cubit = QuranRadioCubit.get(context);
        final connecting = state is QuranRadioLoading || (state is QuranRadioSuccess && state.isBuffering);
        return Column(
          children: [
            QuranRadioPlayButton(
              on: cubit.isOn,
              connecting: connecting,
              onAir: state is QuranRadioSuccess && state.isPlaying && !state.isBuffering,
              onTap: () => toggle(context, cubit),
            ),
            verticalSpace(22.h),
            CustomText(
              text: _statusOf(state, connecting),
              textAlign: TextAlign.center,
              style: getMediumStyle(
                context: context,
                fontSize: 14.sp,
                color: state is QuranRadioError ? ColorsManager.windowLight : ColorsManager.mutedOnDark,
              ),
            ),
          ],
        );
      },
    );
  }

  // Returns the translation key of the status line.
  static String _statusOf(QuranRadioState state, bool connecting) {
    if (state is QuranRadioError) return state.message;
    if (connecting) return TextManager.radioConnecting;
    if (state is QuranRadioSuccess) return TextManager.radioListening;
    return TextManager.radioTapToListen;
  }
}
