import 'package:flutter/material.dart';
import 'package:mishkat/features/reader/presentation/widgets/surah_banner.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya_line_model.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya_mushaf_model.dart';
import 'package:mishkat/features/riwayat/presentation/widgets/riwaya_basmala_line.dart';
import 'package:mishkat/features/riwayat/presentation/widgets/riwaya_text_line.dart';

// One line of a reading's mushaf page: ayah text, a surah header or the basmala.
class RiwayaLine extends StatelessWidget {
  final RiwayaLineModel line;
  final RiwayaMushafModel mushaf;
  final double fontSize;
  final double lineHeight;
  final double width;
  final bool centered;

  // Creates the line.
  const RiwayaLine({
    super.key,
    required this.line,
    required this.mushaf,
    required this.fontSize,
    required this.lineHeight,
    required this.width,
    this.centered = false,
  });

  // Builds the widget that matches the line type.
  @override
  Widget build(BuildContext context) {
    switch (line.type) {
      case RiwayaLineType.surahHeader:
        return SizedBox(
          height: lineHeight,
          child: Center(child: SurahBanner(surah: mushaf.surah(line.surahNumber!), height: lineHeight * 0.88)),
        );
      case RiwayaLineType.basmala:
        return RiwayaBasmalaLine(riwaya: mushaf.riwaya, text: line.text, fontSize: fontSize, lineHeight: lineHeight);
      case RiwayaLineType.text:
        return RiwayaTextLine(
          riwaya: mushaf.riwaya,
          line: line,
          fontSize: fontSize,
          lineHeight: lineHeight,
          width: width,
          centered: centered,
        );
    }
  }
}
