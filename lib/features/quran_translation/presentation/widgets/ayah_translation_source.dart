import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/functions/safe_date_format.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/language/data/models/translation_edition_model.dart';

// The translation's source: who prepared it, the site that serves it, and its version and last update when known.
class AyahTranslationSource extends StatelessWidget {
  final TranslationEditionModel edition;

  // Creates the source lines.
  const AyahTranslationSource({super.key, required this.edition});

  // Builds the title as given, the source and the version line.
  @override
  Widget build(BuildContext context) {
    final style = getRegularStyle(context: context, fontSize: 11.sp, color: ColorsManager.grey, height: 1.5);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: edition.title,
          translate: false,
          style: getRegularStyle(context: context, fontSize: 11.sp, color: ColorsManager.darkLight, height: 1.5),
        ),
        CustomText(
          text: edition.source == TranslationEditionModel.quranCom
              ? TextManager.translationSourceQuranCom
              : TextManager.translationSource,
          style: style,
        ),
        if (edition.version.isNotEmpty && edition.lastUpdate.year > 1970)
          CustomText(
            text: TextManager.translationVersion,
            args: [
              edition.version,
              localizedDigits(context, safeDateFormat(context, DateFormat.yMMMd).format(edition.lastUpdate.toLocal())),
            ],
            style: style,
          ),
      ],
    );
  }
}
