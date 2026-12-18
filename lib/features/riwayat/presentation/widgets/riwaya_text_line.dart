import 'package:flutter/material.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya_line_model.dart';

// Width left free at the line end, relative to the font size, so shaping and rounding never push the last word out.
const double _safetyMarginRatio = 0.35;

// Smallest gap between words on a long line, as a share of a normal space.
const double _minSpaceShare = 0.3;

// Widest gap between words, relative to the font size, before a short line is centered instead of stretched.
const double _maxGapRatio = 1.2;

// Extra gap between words on a centered short line, relative to the font size.
const double _shortLineGapRatio = 0.35;

// Returns the base text style of a reading's mushaf line, without letter spacing so measured widths stay exact.
TextStyle riwayaLineStyle(BuildContext context, Riwaya riwaya, double fontSize, double lineHeight) => getRegularStyle(
      context: context,
      fontSize: fontSize,
      height: lineHeight / fontSize,
      fontFamily: riwaya.fontFamily,
    ).copyWith(letterSpacing: 0, wordSpacing: 0);

// Measures the width of a piece of text in the given style.
double measureRiwayaText(String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.rtl,
    textScaler: TextScaler.noScaling,
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

// How a line is filled: the gap between words, whether it is centered and whether it must be scaled down.
class _LineFill {
  final double spacing;
  final bool centered;
  final bool shrink;

  // Creates the fill.
  const _LineFill(this.spacing, {this.centered = false, this.shrink = false});
}

// Fills a line to the width by widening or tightening the spaces between its words, as the text itself is never changed.
_LineFill _fillLine(List<String> texts, TextStyle style, double width, double fontSize) {
  final gaps = texts.length - 1;
  if (gaps <= 0) return const _LineFill(0, centered: true);
  final room = width - measureRiwayaText(texts.join(' '), style) - fontSize * _safetyMarginRatio;
  final spacing = room / gaps;
  if (room < 0) {
    final minSpacing = -measureRiwayaText(' ', style) * (1 - _minSpaceShare);
    return spacing >= minSpacing ? _LineFill(spacing) : _LineFill(minSpacing, shrink: true);
  }
  if (spacing > fontSize * _maxGapRatio) return _LineFill(fontSize * _shortLineGapRatio, centered: true);
  return _LineFill(spacing);
}

// One printed line of a reading's mushaf, spread to the full width like the printed copy.
class RiwayaTextLine extends StatelessWidget {
  final Riwaya riwaya;
  final RiwayaLineModel line;
  final double fontSize;
  final double lineHeight;
  final double width;
  final bool centered;

  // Creates the line.
  const RiwayaTextLine({
    super.key,
    required this.riwaya,
    required this.line,
    required this.fontSize,
    required this.lineHeight,
    required this.width,
    this.centered = false,
  });

  // Builds the line with ayah-end marks in gold, shrinking the rare line that is still too long.
  @override
  Widget build(BuildContext context) {
    final words = line.words;
    final texts = [for (final w in words) w.text];
    final base = riwayaLineStyle(context, riwaya, fontSize, lineHeight);
    final fill = centered ? const _LineFill(0, centered: true) : _fillLine(texts, base, width, fontSize);
    final style = base.copyWith(wordSpacing: fill.spacing);
    final markerStyle = style.copyWith(color: ColorsManager.secondryDark);
    final text = Text.rich(
      TextSpan(
        children: [
          for (var i = 0; i < words.length; i++)
            TextSpan(text: i < words.length - 1 ? '${texts[i]} ' : texts[i], style: words[i].isAyahEnd ? markerStyle : style),
        ],
      ),
      textAlign: fill.centered ? TextAlign.center : TextAlign.start,
      textDirection: TextDirection.rtl,
      textScaler: TextScaler.noScaling,
      maxLines: 1,
      softWrap: false,
    );
    return SizedBox(
      width: width,
      height: lineHeight,
      child: fill.shrink ? FittedBox(fit: BoxFit.scaleDown, child: text) : text,
    );
  }
}
