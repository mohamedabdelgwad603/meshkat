import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/language/presentation/cubit/language_cubit.dart';
import 'package:mishkat/features/language/presentation/cubit/language_state.dart';
import 'package:mishkat/features/language/presentation/widgets/translation_edition_options.dart';

// Settings section: the current language, which opens the language list, and the translation choice when there are several.
class LanguageSettingsSection extends StatelessWidget {
  // Creates the section.
  const LanguageSettingsSection({super.key});

  // Provides the cubit and builds the section from its state.
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<LanguageCubit>()..load(),
      child: BlocBuilder<LanguageCubit, LanguageState>(
        builder: (context, state) {
          final success = state is LanguageSuccess ? state : null;
          final language = success?.current;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomText(text: TextManager.language, style: getSemiBoldStyle(context: context)),
              verticalSpace(10.h),
              InkWell(
                onTap: () => _openLanguages(context),
                borderRadius: BorderRadius.circular(12.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 6.h),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              text: language?.nativeName ?? '',
                              translate: false,
                              style: getSemiBoldStyle(context: context, fontSize: 15.sp, color: ColorsManager.primaryText),
                            ),
                            if (language != null && language.nativeName != language.englishName)
                              CustomText(
                                text: language.englishName,
                                translate: false,
                                style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.grey),
                              ),
                          ],
                        ),
                      ),
                      Icon(AppIcons.chevron, size: 18.r, color: ColorsManager.grey),
                    ],
                  ),
                ),
              ),
              if (success != null && language != null && language.editions.length > 1) ...[
                Divider(height: 20.h, color: ColorsManager.divider),
                CustomText(text: TextManager.translationChoose, style: getSemiBoldStyle(context: context)),
                verticalSpace(8.h),
                TranslationEditionOptions(
                  editions: language.editions,
                  selectedKey: success.currentEdition?.key,
                  onSelected: LanguageCubit.get(context).selectEdition,
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  // Opens the language list and reloads the choice when coming back.
  Future<void> _openLanguages(BuildContext context) async {
    final cubit = LanguageCubit.get(context);
    await context.pushNamed(PageName.language);
    await cubit.load();
  }
}
