import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_track_model.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_recitations_cubit.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_recitations_state.dart';

// Text tabs over a faint hairline on the dark header for the page's sections: recitations, ibtihalat, adhan and contemporary reciters.
class ClassicSectionTabs extends StatelessWidget {
  final ClassicRecitationsSuccess state;

  // Creates the tabs.
  const ClassicSectionTabs({super.key, required this.state});

  // Returns the translation key naming a kind of recording.
  static String labelOf(ClassicTrackKind kind) {
    switch (kind) {
      case ClassicTrackKind.recitation:
        return TextManager.classicsRecitations;
      case ClassicTrackKind.ibtihal:
        return TextManager.classicsIbtihalat;
      case ClassicTrackKind.adhan:
        return TextManager.classicsAdhan;
      case ClassicTrackKind.contemporary:
        return TextManager.classicsContemporary;
    }
  }

  // Builds one tab per section, the open one underlined in gold.
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: ColorsManager.whiteBorder))),
      child: Row(
        children: [
          for (final kind in state.sections)
            Expanded(
              child: _SectionTab(
                label: labelOf(kind),
                selected: kind == state.kind,
                onTap: () => ClassicRecitationsCubit.get(context).selectKind(kind),
              ),
            ),
        ],
      ),
    );
  }
}

// One section tab.
class _SectionTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  // Creates the tab.
  const _SectionTab({required this.label, required this.selected, required this.onTap});

  // Builds the label and the underline that marks the open section.
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 4.w),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: CustomText(
                text: label,
                maxLines: 1,
                style: selected
                    ? getBoldStyle(context: context, fontSize: 14.sp, color: ColorsManager.white)
                    : getMediumStyle(context: context, fontSize: 14.sp, color: ColorsManager.mutedOnDark),
              ),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 2.h,
            margin: EdgeInsets.symmetric(horizontal: 18.w),
            decoration: BoxDecoration(
              color: selected ? ColorsManager.secondry : ColorsManager.transparent,
              borderRadius: BorderRadius.circular(1.r),
            ),
          ),
        ],
      ),
    );
  }
}
