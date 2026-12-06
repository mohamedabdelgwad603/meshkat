import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/core/utills/widgets/feature_card_frame.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_track_model.dart';
import 'package:mishkat/features/classic_recitations/presentation/widgets/classic_section_tabs.dart';
import 'package:mishkat/features/classic_recitations/presentation/widgets/classics_home_chip.dart';
import 'package:mishkat/features/classic_recitations/presentation/widgets/vintage_microphone_painter.dart';

// Home card that opens the timeless recitations, with chips that jump straight to each section, the contemporaries highlighted.
class ClassicsHomeCard extends StatelessWidget {
  // Creates the card.
  const ClassicsHomeCard({super.key});

  // Builds the title, the reciters' names and the section chips over the microphone backdrop.
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: FeatureCardFrame(
        onTap: () => _open(context),
        background: VintageMicrophonePainter(textDirection: Directionality.of(context)),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: TextManager.classicsTitle,
                      style: getBoldStyle(
                        context: context,
                        fontSize: 18.sp,
                        color: ColorsManager.secondry,
                        fontFamily: FontManager.heading,
                      ),
                    ),
                    verticalSpace(4.h),
                    CustomText(
                      text: TextManager.classicsHomeHint,
                      maxLines: 2,
                      style: getRegularStyle(
                          context: context, fontSize: 12.sp, color: ColorsManager.mutedOnDark, height: 1.5),
                    ),
                    verticalSpace(10.h),
                    Wrap(
                      spacing: 6.w,
                      runSpacing: 6.h,
                      children: [
                        for (final kind in _sections)
                          ClassicsHomeChip(
                            label: ClassicSectionTabs.labelOf(kind),
                            highlighted: kind == ClassicTrackKind.contemporary,
                            onTap: () => _open(context, kind: kind),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  // Sections shown as chips, in the page's order.
  static const List<ClassicTrackKind> _sections = [
    ClassicTrackKind.recitation,
    ClassicTrackKind.ibtihal,
    ClassicTrackKind.adhan,
    ClassicTrackKind.contemporary,
  ];

  // Opens the page, on the given section when one is chosen.
  void _open(BuildContext context, {ClassicTrackKind? kind}) =>
      context.pushNamed(PageName.classicRecitations, arguments: kind);
}
