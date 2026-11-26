import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/config/routes/route_arguments.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/functions/share_text.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/core/utills/widgets/round_icon_button.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_pattern_card.dart';
import 'package:mishkat/features/home/data/models/daily_ayah_model.dart';
import 'package:mishkat/core/utills/app_icons.dart';

// Patterned cream card with the ayah of the day and listen, tafsir and share actions.
class DailyAyahCard extends StatelessWidget {
  final DailyAyahModel ayah;

  // Creates the card for the given ayah.
  const DailyAyahCard({super.key, required this.ayah});

  // Builds the ayah text, divider, reference and actions.
  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final surahName = isArabic ? ayah.surahName : ayah.surahEnglishName;
    return FajrPatternCard(
      padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => context.pushNamed(
              PageName.reader,
              arguments: ReaderArgs(surahNumber: ayah.surahNumber, initialAyah: ayah.ayahNumber),
            ),
            child: CustomText(
              text: ayah.text,
              translate: false,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: getRegularStyle(
                context: context,
                fontSize: 20.sp,
                height: 1.9,
                color: ColorsManager.primary,
                fontFamily: FontManager.quran,
              ),
            ),
          ),
          verticalSpace(10.h),
          const Divider(height: 1, color: ColorsManager.divider),
          verticalSpace(6.h),
          Row(
            children: [
              Expanded(
                child: CustomText(
                  text: TextManager.surahAyahRef,
                  args: [surahName, localizedDigits(context, ayah.ayahNumber)],
                  style: getMediumStyle(context: context, fontSize: 13.sp, color: ColorsManager.secondryDark),
                ),
              ),
              RoundIconButton(
                icon: AppIcons.play,
                semanticLabel: TextManager.listenAction,
                onPressed: () => context.pushNamed(
                  PageName.player,
                  arguments: PlayerArgs(surahNumber: ayah.surahNumber, startAyah: ayah.ayahNumber),
                ),
              ),
              RoundIconButton(
                icon: AppIcons.tafsir,
                semanticLabel: TextManager.tafsirAction,
                onPressed: () => context.pushNamed(
                  PageName.tafsir,
                  arguments: TafsirArgs(surahNumber: ayah.surahNumber, ayahNumber: ayah.ayahNumber),
                ),
              ),
              Builder(
                builder: (buttonContext) => RoundIconButton(
                  icon: AppIcons.share,
                  semanticLabel: TextManager.shareAction,
                  onPressed: () => _share(buttonContext, surahName),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Shares the ayah text with its reference.
  void _share(BuildContext context, String surahName) {
    final reference = TextManager.surahAyahRef.tr(args: [surahName, ayah.ayahNumber.toString()]);
    shareText(context, '﴿${ayah.text}﴾\n$reference');
  }
}
