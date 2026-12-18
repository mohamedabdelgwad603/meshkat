import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
import 'package:mishkat/features/reader/data/models/mushaf_surah_model.dart';
import 'package:mishkat/features/reader/presentation/widgets/go_to_ayah_sheet.dart';
import 'package:mishkat/features/surahs/presentation/cubit/surahs_cubit.dart';
import 'package:mishkat/features/surahs/presentation/cubit/surahs_state.dart';

// Gold link in the index, «انتقل إلى آية», that asks for a surah and ayah number and opens the mushaf on it.
class GoToAyahLink extends StatelessWidget {
  // Creates the link.
  const GoToAyahLink({super.key});

  // Opens the sheet with the loaded surahs and pushes the reader on the chosen ayah with it shaded.
  Future<void> _open(BuildContext context) async {
    final state = SurahsCubit.get(context).state;
    if (state is! SurahsSuccess) return;
    final surahs = [
      for (final s in state.surahs)
        MushafSurahModel(
          number: s.number,
          name: s.name,
          englishName: s.englishName,
          isMeccan: s.isMeccan,
          ayahCount: s.numberOfAyahs,
        ),
    ];
    final target = await showGoToAyahSheet(context, surahs: surahs, initialSurah: 1);
    if (target == null || !context.mounted) return;
    context.pushNamed(
      PageName.reader,
      arguments: ReaderArgs(surahNumber: target.surah, initialAyah: target.ayah, highlightAyah: true),
    );
  }

  // Builds the tappable line with an icon, the label and a small arrow, shown once the surahs are loaded.
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurahsCubit, SurahsState>(
      buildWhen: (a, b) => (a is SurahsSuccess) != (b is SurahsSuccess),
      builder: (context, state) {
        if (state is! SurahsSuccess) return const SizedBox.shrink();
        return InkWell(
          borderRadius: BorderRadius.circular(10.r),
          onTap: () => _open(context),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(AppIcons.goToAyah, size: 16.r, color: ColorsManager.secondryDark),
                horizontalSpace(6.w),
                Flexible(
                  child: CustomText(
                    text: TextManager.goToAyahTitle,
                    maxLines: 1,
                    style: getSemiBoldStyle(context: context, fontSize: 13.sp, color: ColorsManager.secondryDark),
                  ),
                ),
                horizontalSpace(2.w),
                Icon(AppIcons.chevron, size: 14.r, color: ColorsManager.secondryDark),
              ],
            ),
          ),
        );
      },
    );
  }
}
