import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya_mushaf_model.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya_page_model.dart';
import 'package:mishkat/features/riwayat/presentation/widgets/riwaya_line.dart';

// Number of lines on a printed page of the King Fahd Complex mushaf.
const int _linesPerPage = 15;

// Font size to line height ratio that leaves room for the stacked marks of the mushaf font.
const double _lineHeightRatio = 1.8;

// Width at font size 100 of nineteen in twenty lines of the Warsh and Qalun mushafs once their spaces are tightened to half.
const double referenceRiwayaLineWidth = 1840;

// One page of a reading's mushaf fitted to the screen: its fifteen printed lines and the page number.
class RiwayaPage extends StatelessWidget {
  final RiwayaPageModel page;
  final RiwayaMushafModel mushaf;

  // Creates the page.
  const RiwayaPage({super.key, required this.page, required this.mushaf});

  // Builds the lines at one font size shared by every page, ignoring the system text scale so the page always fits.
  @override
  Widget build(BuildContext context) {
    return MediaQuery.withNoTextScaling(
      child: Padding(
        padding: EdgeInsets.fromLTRB(6.w, 4.h, 6.w, 6.h + MediaQuery.paddingOf(context).bottom),
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final lineHeight = constraints.maxHeight / _linesPerPage;
                  final fontSize = min(
                    lineHeight / _lineHeightRatio,
                    100 * (constraints.maxWidth - 4) / referenceRiwayaLineWidth,
                  );
                  return Column(
                    mainAxisAlignment: page.isOpening ? MainAxisAlignment.center : MainAxisAlignment.start,
                    children: [
                      for (final line in page.lines)
                        RiwayaLine(
                          line: line,
                          mushaf: mushaf,
                          fontSize: fontSize,
                          lineHeight: lineHeight,
                          width: constraints.maxWidth,
                          centered: page.isOpening,
                        ),
                    ],
                  );
                },
              ),
            ),
            CustomText(
              text: localizedDigits(context, page.number),
              translate: false,
              style: getMediumStyle(context: context, fontSize: 12.sp, color: ColorsManager.grey),
            ),
          ],
        ),
      ),
    );
  }
}
