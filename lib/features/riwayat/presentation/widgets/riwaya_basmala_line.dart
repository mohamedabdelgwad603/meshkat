import 'package:flutter/material.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya.dart';

// Centered basmala line written as the reading's mushaf prints it.
class RiwayaBasmalaLine extends StatelessWidget {
  final Riwaya riwaya;
  final String text;
  final double fontSize;
  final double lineHeight;

  // Creates the basmala line at the page's font size and line height.
  const RiwayaBasmalaLine({
    super.key,
    required this.riwaya,
    required this.text,
    required this.fontSize,
    required this.lineHeight,
  });

  // Builds the basmala in the reading's font.
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: lineHeight,
      child: Center(
        child: CustomText(
          text: text,
          translate: false,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          maxLines: 1,
          style: getRegularStyle(
            context: context,
            fontSize: fontSize,
            height: lineHeight / fontSize,
            color: ColorsManager.primaryText,
            fontFamily: riwaya.fontFamily,
          ),
        ),
      ),
    );
  }
}
