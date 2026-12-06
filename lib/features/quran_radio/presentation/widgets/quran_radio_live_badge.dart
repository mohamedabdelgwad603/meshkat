import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';

// "Live" pill whose red dot pulses while the broadcast is sounding.
class QuranRadioLiveBadge extends StatefulWidget {
  final bool onAir;

  // Creates the badge.
  const QuranRadioLiveBadge({super.key, required this.onAir});

  // Creates the badge's state.
  @override
  State<QuranRadioLiveBadge> createState() => _QuranRadioLiveBadgeState();
}

// Runs the pulse of the red dot.
class _QuranRadioLiveBadgeState extends State<QuranRadioLiveBadge> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900), lowerBound: 0.35);

  // Starts the pulse when the badge opens on air.
  @override
  void initState() {
    super.initState();
    _sync();
  }

  // Starts or stops the pulse when the broadcast starts or stops.
  @override
  void didUpdateWidget(covariant QuranRadioLiveBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.onAir != widget.onAir) _sync();
  }

  // Matches the pulse to whether the broadcast is sounding.
  void _sync() {
    if (widget.onAir) {
      _pulse.repeat(reverse: true);
    } else {
      _pulse.value = 1;
    }
  }

  // Releases the animation.
  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  // Builds the dot and the word inside the pill.
  @override
  Widget build(BuildContext context) {
    final color = widget.onAir ? ColorsManager.red : ColorsManager.mutedOnDark;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: ColorsManager.whiteOverlay,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: ColorsManager.whiteBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: _pulse,
            child: Container(width: 8.r, height: 8.r, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          ),
          horizontalSpace(8.w),
          CustomText(
            text: TextManager.radioLive,
            style: getSemiBoldStyle(context: context, fontSize: 12.sp, color: ColorsManager.white),
          ),
        ],
      ),
    );
  }
}
