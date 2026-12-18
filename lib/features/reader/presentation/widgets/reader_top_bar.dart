import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/config/routes/route_arguments.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/core/utills/widgets/round_icon_button.dart';
import 'package:mishkat/features/bookmarks/presentation/cubit/bookmarks_cubit.dart';
import 'package:mishkat/features/bookmarks/presentation/cubit/bookmarks_state.dart';
import 'package:mishkat/features/reader/presentation/cubit/reader_cubit.dart';
import 'package:mishkat/features/reader/presentation/cubit/reader_state.dart';
import 'package:mishkat/features/reader/presentation/widgets/go_to_ayah_sheet.dart';
import 'package:mishkat/features/riwayat/presentation/widgets/riwaya_picker_sheet.dart';
import 'package:mishkat/core/utills/app_icons.dart';

// Reader top bar: back, the page's surah with its juz and page, go to ayah, the reading switch and the bookmark button.
class ReaderTopBar extends StatelessWidget {
  // Creates the top bar.
  const ReaderTopBar({super.key});

  // Builds the bar from the reader and bookmarks states.
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 8.h),
      child: BlocBuilder<ReaderCubit, ReaderState>(
        builder: (context, state) {
          final success = state is ReaderSuccess ? state : null;
          return Row(
            children: [
              RoundIconButton(
                icon: AppIcons.back,
                semanticLabel: TextManager.backAction,
                onPressed: () => context.pop(),
              ),
              Expanded(child: success == null ? const SizedBox.shrink() : _TitleBlock(state: success)),
              if (success != null) _GoToAyahButton(state: success),
              if (success != null) _RiwayaButton(pageIndex: success.currentPageIndex),
              if (success != null) _BookmarkButton(state: success),
            ],
          );
        },
      ),
    );
  }
}

// Surah name with the juz and page of the visible page.
class _TitleBlock extends StatelessWidget {
  final ReaderSuccess state;

  // Creates the title block.
  const _TitleBlock({required this.state});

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
          text: TextManager.juzPage,
          args: [localizedDigits(context, page.juz), localizedDigits(context, page.number)],
          style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.grey),
        ),
      ],
    );
  }
}

// Saves or unsaves the selected ayah, or the first ayah that starts on the visible page.
class _BookmarkButton extends StatelessWidget {
  final ReaderSuccess state;

  // Creates the button.
  const _BookmarkButton({required this.state});

  // Builds a filled or outlined bookmark icon.
  @override
  Widget build(BuildContext context) {
    final target = state.hasSelection
        ? (surah: state.selectedSurah!, ayah: state.selectedAyah!)
        : state.mushaf.firstAyahStartingOn(state.currentPageIndex);
    return BlocBuilder<BookmarksCubit, BookmarksState>(
      builder: (context, bookmarks) {
        final saved = bookmarks is BookmarksSuccess && bookmarks.isSaved(target.surah, target.ayah);
        return RoundIconButton(
          icon: saved ? AppIcons.bookmarkFilled : AppIcons.bookmark,
          semanticLabel: TextManager.bookmarkPage,
          iconColor: saved ? ColorsManager.secondry : ColorsManager.primaryText,
          onPressed: () async {
            final nowSaved = await ReaderCubit.get(context).toggleBookmark(target.surah, target.ayah);
            if (!context.mounted) return;
            context.showSnack(CustomText(
              text: nowSaved ? TextManager.bookmarkAdded : TextManager.bookmarkRemoved,
              style: getMediumStyle(context: context, color: ColorsManager.white),
            ));
          },
        );
      },
    );
  }
}

// Opens the reading picker and shows Warsh or Qalun on the same page in their own reader, leaving this one as it is.
class _RiwayaButton extends StatelessWidget {
  final int pageIndex;

  // Creates the button for the visible page.
  const _RiwayaButton({required this.pageIndex});

  // Builds the round book button.
  @override
  Widget build(BuildContext context) {
    return RoundIconButton(
      icon: AppIcons.book,
      semanticLabel: TextManager.riwayaTitle,
      iconColor: ColorsManager.primaryText,
      onPressed: () => showRiwayaPickerSheet(
        context,
        current: null,
        onPick: (riwaya) {
          if (riwaya == null) return;
          context.pushNamed(PageName.riwayaReader, arguments: RiwayaReaderArgs(riwaya: riwaya, pageIndex: pageIndex));
        },
      ),
    );
  }
}

// Opens the go-to-ayah sheet on the visible surah and moves the mushaf to the chosen ayah.
class _GoToAyahButton extends StatelessWidget {
  final ReaderSuccess state;

  // Creates the button.
  const _GoToAyahButton({required this.state});

  // Builds the round numbered-list button.
  @override
  Widget build(BuildContext context) {
    return RoundIconButton(
      icon: AppIcons.goToAyah,
      semanticLabel: TextManager.goToAyahTitle,
      iconColor: ColorsManager.primaryText,
      onPressed: () async {
        final cubit = ReaderCubit.get(context);
        final target = await showGoToAyahSheet(
          context,
          surahs: state.mushaf.surahs,
          initialSurah: state.currentSurah.number,
        );
        if (target == null) return;
        cubit.goToAyah(target.surah, target.ayah);
      },
    );
  }
}
