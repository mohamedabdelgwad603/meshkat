import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';

// Three small bars that rise and fall while a recording plays, and rest at mid height while it is paused.
class ClassicPlayingBars extends StatefulWidget {
  final bool playing;

  // Creates the bars.
  const ClassicPlayingBars({super.key, required this.playing});

  // Creates the state that runs the animation.
  @override
  State<ClassicPlayingBars> createState() => _ClassicPlayingBarsState();
}

// Runs a looping animation only while playing.
class _ClassicPlayingBarsState extends State<ClassicPlayingBars> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  // Starts the loop when the recording is already playing.
  @override
  void initState() {
    super.initState();
    if (widget.playing) _controller.repeat();
  }

  // Starts or stops the loop when playback changes.
  @override
  void didUpdateWidget(covariant ClassicPlayingBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.playing && !_controller.isAnimating) _controller.repeat();
    if (!widget.playing && _controller.isAnimating) _controller.stop();
  }

  // Releases the animation.
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Builds the three bars, each on its own phase.
  @override
  Widget build(BuildContext context) {
    final maxHeight = 14.r;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => SizedBox(
        height: maxHeight,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < 3; i++)
              Container(
                width: 3.r,
                margin: EdgeInsets.symmetric(horizontal: 1.r),
                height: widget.playing
                    ? maxHeight * (0.3 + 0.7 * (0.5 + 0.5 * math.sin(2 * math.pi * (_controller.value + i * 0.33))))
                    : maxHeight * 0.45,
                decoration: BoxDecoration(color: ColorsManager.secondry, borderRadius: BorderRadius.circular(1.r)),
              ),
          ],
        ),
      ),
    );
  }
}
