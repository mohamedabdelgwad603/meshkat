import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/features/ayah_search/data/models/ayah_search_result_model.dart';

// The ayah, or the part of a long ayah around the match, in the mushaf font with the match shaded in gold.
class AyahSearchSnippet extends StatelessWidget {
  final AyahSearchResultModel result;

  // Creates the text for the given result.
  const AyahSearchSnippet({super.key, required this.result});

  // Ellipsis shown where a long ayah was cut.
  static const String _cut = '… ';

  // Builds the text before, inside and after the match as spans.
  @override
  Widget build(BuildContext context) {
    final style = getRegularStyle(
      context: context,
      fontSize: 19.sp,
      height: 2,
      color: ColorsManager.onSurface,
      fontFamily: FontManager.quran,
    );
    final highlighted = style.copyWith(color: ColorsManager.secondryDark, backgroundColor: ColorsManager.goldOverlay);
    final text = result.snippet;
    return Text.rich(
      TextSpan(
        children: [
          if (result.cutBefore) TextSpan(text: _cut, style: style.copyWith(color: ColorsManager.grey)),
          TextSpan(text: text.substring(0, result.matchStart), style: style),
          TextSpan(text: text.substring(result.matchStart, result.matchEnd), style: highlighted),
          TextSpan(text: text.substring(result.matchEnd), style: style),
          if (result.cutAfter) TextSpan(text: ' …', style: style.copyWith(color: ColorsManager.grey)),
        ],
      ),
      textDirection: TextDirection.rtl,
    );
  }
}
