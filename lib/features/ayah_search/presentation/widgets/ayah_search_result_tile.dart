import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/config/routes/route_arguments.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/ayah_search/data/models/ayah_search_result_model.dart';
import 'package:mishkat/features/ayah_search/presentation/widgets/ayah_search_snippet.dart';

// One ayah found, with its surah and number, which opens in the mushaf when tapped.
class AyahSearchResultTile extends StatelessWidget {
  final AyahSearchResultModel result;

  // Creates the tile for the given result.
  const AyahSearchResultTile({super.key, required this.result});

  // Builds the reference line and the ayah with the match shaded.
  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    return Material(
      color: ColorsManager.surface,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: () => context.pushNamed(
          PageName.reader,
          arguments: ReaderArgs(surahNumber: result.surahNumber, initialAyah: result.ayahNumber, highlightAyah: true),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 10.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: CustomText(
                      text: TextManager.surahAyahRef,
                      args: [result.displaySurah(isArabic), localizedDigits(context, result.ayahNumber)],
                      style: getSemiBoldStyle(context: context, fontSize: 12.sp, color: ColorsManager.primaryText),
                    ),
                  ),
                  Icon(AppIcons.book, size: 16.r, color: ColorsManager.grey),
                ],
              ),
              verticalSpace(4.h),
              AyahSearchSnippet(result: result),
            ],
          ),
        ),
      ),
    );
  }
}
