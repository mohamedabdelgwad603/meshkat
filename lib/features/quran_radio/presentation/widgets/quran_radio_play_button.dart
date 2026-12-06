import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/text_manager.dart';

// Large gold play button inside soft rings that ripple outwards while the broadcast is sounding.
class QuranRadioPlayButton extends StatefulWidget {
  final bool on;
  final bool connecting;
  final bool onAir;
  final VoidCallback onTap;

  // Creates the button.
  const QuranRadioPlayButton({
    super.key,
    required this.on,
    required this.connecting,
    required this.onAir,
    required this.onTap,
  });

  // Creates the button's state.
  @override
  State<QuranRadioPlayButton> createState() => _QuranRadioPlayButtonState();
}

// Runs the ripple of the rings.
class _QuranRadioPlayButtonState extends State<QuranRadioPlayButton> with SingleTickerProviderStateMixin {
  late final AnimationController _ripple = AnimationController(vsync: this, duration: const Duration(seconds: 3));

  // Starts the ripple when the button opens on air.
  @override
  void initState() {
    super.initState();
    _sync();
  }

  // Starts or stops the ripple when the broadcast starts or stops.
  @override
  void didUpdateWidget(covariant QuranRadioPlayButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.onAir != widget.onAir) _sync();
  }

  // Matches the ripple to whether the broadcast is sounding.
  void _sync() => widget.onAir ? _ripple.repeat() : _ripple.stop();

  // Releases the animation.
  @override
  void dispose() {
    _ripple.dispose();
    super.dispose();
  }

  // Builds the rings around the gold disc and its icon or spinner.
  @override
  Widget build(BuildContext context) {
    final size = 196.r;
    final disc = 104.r;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _ripple,
            builder: (context, _) => CustomPaint(
              size: Size.square(size),
              painter: _RingsPainter(progress: widget.onAir ? _ripple.value : null, inner: disc / 2),
            ),
          ),
          Semantics(
            button: true,
            label: (widget.on ? TextManager.radioStop : TextManager.radioPlay).tr(context: context),
            child: GestureDetector(
              onTap: widget.onTap,
              child: Container(
                width: disc,
                height: disc,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [ColorsManager.windowLight, ColorsManager.secondry],
                  ),
                  boxShadow: [BoxShadow(color: ColorsManager.goldOverlay, blurRadius: 30.r, spreadRadius: 4.r)],
                ),
                child: widget.connecting
                    ? Padding(
                        padding: EdgeInsets.all(36.r),
                        child: const CircularProgressIndicator(strokeWidth: 2.4, color: ColorsManager.primaryMiddle),
                      )
                    : Icon(widget.on ? AppIcons.stop : AppIcons.play, color: ColorsManager.primaryMiddle, size: 38.r),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Paints two still gold rings, and while on air three rings that grow and fade outwards from the disc.
class _RingsPainter extends CustomPainter {
  final double? progress;
  final double inner;

  // Creates the painter; a null progress draws the rings still.
  const _RingsPainter({required this.progress, required this.inner});

  // Draws the rings.
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outer = size.shortestSide / 2;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final f in [0.45, 0.8]) {
      canvas.drawCircle(
          center, inner + (outer - inner) * f, line..color = ColorsManager.goldBorder.withValues(alpha: 0.35));
    }
    final p = progress;
    if (p == null) return;
    for (var i = 0; i < 3; i++) {
      final t = (p + i / 3) % 1;
      canvas.drawCircle(
        center,
        inner + (outer - inner) * t,
        line
          ..strokeWidth = 1.6
          ..color = ColorsManager.secondry.withValues(alpha: 0.55 * (1 - t)),
      );
    }
  }

  // Repaints as the ripple moves.
  @override
  bool shouldRepaint(covariant _RingsPainter oldDelegate) => oldDelegate.progress != progress;
}
