import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/config/routes/route_arguments.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/core/utills/widgets/round_icon_button.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya.dart';
import 'package:mishkat/features/riwayat/presentation/cubit/riwaya_reader_cubit.dart';
import 'package:mishkat/features/riwayat/presentation/cubit/riwaya_reader_state.dart';
import 'package:mishkat/features/riwayat/presentation/widgets/riwaya_picker_sheet.dart';

// Top bar of a reading's mushaf: back, the page's surah with the reading, juz and page, and the reading switch.
class RiwayaTopBar extends StatelessWidget {
  final Riwaya riwaya;

  // Creates the top bar for the given reading.
  const RiwayaTopBar({super.key, required this.riwaya});

  // Builds the bar from the reader state.
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 8.h),
      child: BlocBuilder<RiwayaReaderCubit, RiwayaReaderState>(
        builder: (context, state) {
          final success = state is RiwayaReaderSuccess ? state : null;
          return Row(
            children: [
              RoundIconButton(
                icon: AppIcons.back,
                semanticLabel: TextManager.backAction,
                onPressed: () => context.pop(),
              ),
              Expanded(child: success == null ? const SizedBox.shrink() : _TitleBlock(riwaya: riwaya, state: success)),
              RoundIconButton(
                icon: AppIcons.book,
                semanticLabel: TextManager.riwayaTitle,
                iconColor: ColorsManager.primaryText,
                onPressed: () => _switchRiwaya(context, success?.currentPageIndex ?? 0),
              ),
            ],
          );
        },
      ),
    );
  }

  // Lets the reader pick another reading: Hafs goes back to the main reader, another one opens on the same page.
  void _switchRiwaya(BuildContext context, int pageIndex) {
    showRiwayaPickerSheet(
      context,
      current: riwaya,
      onPick: (picked) {
        if (picked == null) {
          context.pop();
          return;
        }
        context.pushReplacementNamed(
          PageName.riwayaReader,
          arguments: RiwayaReaderArgs(riwaya: picked, pageIndex: pageIndex),
        );
      },
    );
  }
}

// Surah name with the reading, juz and page of the visible page.
class _TitleBlock extends StatelessWidget {
  final Riwaya riwaya;
  final RiwayaReaderSuccess state;

  // Creates the title block.
  const _TitleBlock({required this.riwaya, required this.state});

  // Builds the two-line title.
  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final page = state.currentPage;
    final surah = state.currentSurah;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomText(
          text: isArabic ? surah.shortName : surah.englishName,
          translate: false,
          maxLines: 1,
          style: getBoldStyle(
            context: context,
            fontSize: 20.sp,
            color: ColorsManager.primaryText,
            fontFamily: FontManager.heading,
            height: 1.2,
          ),
        ),
        CustomText(
          text: '${riwaya.label.tr(context: context)} · '
              '${TextManager.juzPage.tr(context: context, args: [localizedDigits(context, page.juz), localizedDigits(context, page.number)])}',
          translate: false,
          maxLines: 1,
          style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.grey),
        ),
      ],
    );
  }
}
