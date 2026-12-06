import 'package:flutter/material.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';

// A duration written as h:mm:ss or m:ss with the app's digits.
class ClassicTimeText extends StatelessWidget {
  final Duration duration;
  final TextStyle style;

  // Creates the text.
  const ClassicTimeText({super.key, required this.duration, required this.style});

  // Formats a duration as h:mm:ss or m:ss.
  static String format(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    return h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
  }

  // Builds the text left to right so the colons stay in place in Arabic.
  @override
  Widget build(BuildContext context) => CustomText(
        text: localizedDigits(context, format(duration)),
        translate: false,
        textDirection: TextDirection.ltr,
        style: style,
      );
}
