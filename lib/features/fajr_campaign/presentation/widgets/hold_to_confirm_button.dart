import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';

// Round button that confirms only after being held for the given time, filling a ring while held; label and hint are translation keys.
class HoldToConfirmButton extends StatefulWidget {
  final String label;
  final String hint;
  final Duration holdDuration;
  final VoidCallback onConfirmed;

  // Creates the button.
  const HoldToConfirmButton({
    super.key,
    required this.label,
    required this.hint,
    required this.onConfirmed,
    this.holdDuration = const Duration(seconds: 2),
  });

  // Creates the button state.
  @override
  State<HoldToConfirmButton> createState() => _HoldToConfirmButtonState();
}

// Drives the ring and fires once it is full.
class _HoldToConfirmButtonState extends State<HoldToConfirmButton> with SingleTickerProviderStateMixin {
  late final AnimationController _progress = AnimationController(vsync: this, duration: widget.holdDuration)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onConfirmed();
    });

  // Releases the animation controller.
  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  // Builds the ring, the button and the hint.
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTapDown: (_) => _progress.forward(),
          onTapUp: (_) => _cancel(),
          onTapCancel: _cancel,
          child: SizedBox.square(
            dimension: 150.r,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedBuilder(
                  animation: _progress,
                  builder: (_, __) => SizedBox.square(
                    dimension: 150.r,
                    child: CircularProgressIndicator(
                      value: _progress.value,
                      strokeWidth: 8.r,
                      color: ColorsManager.secondry,
                      backgroundColor: ColorsManager.whiteOverlay,
                    ),
                  ),
                ),
                Container(
                  width: 120.r,
                  height: 120.r,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: ColorsManager.secondry, shape: BoxShape.circle),
                  child: CustomText(
                    text: widget.label,
                    textAlign: TextAlign.center,
                    style: getBoldStyle(context: context, fontSize: 18.sp, color: ColorsManager.primaryText),
                  ),
                ),
              ],
            ),
          ),
        ),
        verticalSpace(12.h),
        CustomText(
            text: widget.hint,
            style: getRegularStyle(context: context, fontSize: 13.sp, color: ColorsManager.mutedOnDark)),
      ],
    );
  }

  // Empties the ring when the finger lifts before it is full.
  void _cancel() {
    if (_progress.isCompleted) return;
    _progress.reverse();
  }
}
