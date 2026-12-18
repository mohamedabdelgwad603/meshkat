import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/features/language/presentation/cubit/language_cubit.dart';
import 'package:mishkat/core/utills/functions/dismiss_keyboard.dart';

// Search box that filters the languages by their own name, English name or code.
class LanguageSearchField extends StatelessWidget {
  // Creates the search field.
  const LanguageSearchField({super.key});

  // Builds the rounded text field.
  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16.r),
      borderSide: BorderSide(color: ColorsManager.greyLight),
    );
    return TextField(
      onTapOutside: dismissKeyboard,
      onChanged: LanguageCubit.get(context).search,
      textInputAction: TextInputAction.search,
      style: getRegularStyle(context: context, fontSize: 15.sp),
      decoration: InputDecoration(
        hintText: TextManager.languageSearch.tr(context: context),
        hintStyle: getRegularStyle(context: context, fontSize: 15.sp, color: ColorsManager.grey),
        prefixIcon: Icon(AppIcons.search, size: 20.r, color: ColorsManager.grey),
        filled: true,
        fillColor: ColorsManager.surface,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(vertical: 14.h),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(borderSide: const BorderSide(color: ColorsManager.secondry, width: 1.4)),
      ),
    );
  }
}
