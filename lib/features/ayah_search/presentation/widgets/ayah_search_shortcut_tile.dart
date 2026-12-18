import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/config/routes/route_arguments.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';

// Row offering to look for the typed words inside the ayahs, opening the ayah search with them.
class AyahSearchShortcutTile extends StatelessWidget {
  final String query;

  // Creates the row for the given typed words.
  const AyahSearchShortcutTile({super.key, required this.query});

  // Builds the tappable row.
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: () => context.pushNamed(PageName.ayahSearch, arguments: AyahSearchArgs(initialQuery: query.trim())),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 4.w),
        child: Row(
          children: [
            Icon(AppIcons.search, size: 20.r, color: ColorsManager.secondry),
            horizontalSpace(12.w),
            Expanded(
              child: CustomText(
                text: TextManager.ayahSearchInAyahs,
                args: [query.trim()],
                maxLines: 1,
                style: getSemiBoldStyle(context: context, fontSize: 14.sp, color: ColorsManager.primaryText),
              ),
            ),
            Icon(AppIcons.chevron, size: 16.r, color: ColorsManager.grey),
          ],
        ),
      ),
    );
  }
}
