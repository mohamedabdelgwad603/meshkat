import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/config/routes/route_arguments.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/api/end_points.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/functions/share_text.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/core/utills/widgets/measure_size.dart';
import 'package:mishkat/core/utills/widgets/round_icon_button.dart';
import 'package:mishkat/features/bookmarks/presentation/cubit/bookmarks_cubit.dart';
import 'package:mishkat/features/bookmarks/presentation/cubit/bookmarks_state.dart';
import 'package:mishkat/features/quran_translation/presentation/cubit/ayah_translation_cubit.dart';
import 'package:mishkat/features/quran_translation/presentation/widgets/ayah_translation_card.dart';
import 'package:mishkat/features/reader/data/models/ayah_model.dart';
import 'package:mishkat/features/reader/presentation/cubit/reader_cubit.dart';
import 'package:mishkat/features/reader/presentation/cubit/reader_state.dart';
import 'package:mishkat/features/reader/presentation/widgets/ayah_action_button.dart';
import 'package:mishkat/features/reader/presentation/widgets/tafsir_preview_card.dart';
import 'package:mishkat/features/mutashabihat/presentation/widgets/mutashabihat_banner.dart';
import 'package:mishkat/features/reflections/data/requests_params/save_reflection_params.dart';
import 'package:mishkat/features/reflections/presentation/widgets/reflect_action_button.dart';
import 'package:mishkat/features/tafsir/presentation/cubit/tafsir_cubit.dart';
import 'package:mishkat/core/utills/app_icons.dart';

// Bottom panel that slides up when an ayah is selected, with actions, the meaning's translation and a tafsir preview.
class AyahActionsSheet extends StatelessWidget {
  final ValueChanged<double> onHeightChanged;

  // Creates the panel, reporting its height so the pages can scroll above it.
  const AyahActionsSheet({super.key, required this.onHeightChanged});

  // Shows or hides the panel based on the selected ayah.
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReaderCubit, ReaderState>(
      buildWhen: (a, b) =>
          b is ReaderSuccess &&
          (a is! ReaderSuccess || a.selectedSurah != b.selectedSurah || a.selectedAyah != b.selectedAyah),
      builder: (context, state) {
        final success = state is ReaderSuccess ? state : null;
        final ayah = success?.selectedAyahModel;
        final surah = success != null && success.hasSelection ? success.mushaf.surah(success.selectedSurah!) : null;
        return MeasureSize(
          onChange: (size) => onHeightChanged(size.height),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            transitionBuilder: (child, animation) => SlideTransition(
              position: Tween(begin: const Offset(0, 1), end: Offset.zero)
                  .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
              child: child,
            ),
            child: ayah == null || surah == null
                ? const SizedBox.shrink(key: ValueKey('none'))
                : _SheetContent(
                    key: ValueKey('${surah.number}:${ayah.numberInSurah}'),
                    surahNumber: surah.number,
                    surahName: surah.shortName,
                    surahEnglishName: surah.englishName,
                    ayah: ayah,
                  ),
          ),
        );
      },
    );
  }
}

// Panel content for one selected ayah.
class _SheetContent extends StatelessWidget {
  final int surahNumber;
  final String surahName;
  final String surahEnglishName;
  final AyahModel ayah;

  // Creates the content.
  const _SheetContent({
    super.key,
    required this.surahNumber,
    required this.surahName,
    required this.surahEnglishName,
    required this.ayah,
  });

  // Largest share of the screen height the panel may take before its content scrolls.
  static const double _maxHeightFactor = 0.6;

  // Builds the fixed handle and title above the scrollable actions, mutashabihat strip and tafsir.
  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * _maxHeightFactor),
      decoration: BoxDecoration(
        color: ColorsManager.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        boxShadow: [BoxShadow(color: ColorsManager.shadow, blurRadius: 36.r, offset: Offset(0, -10.h))],
      ),
      padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 16.h + MediaQuery.paddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(color: ColorsManager.greyLight, borderRadius: BorderRadius.circular(2.r)),
            ),
          ),
          verticalSpace(12.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: TextManager.ayahN,
                      args: [localizedDigits(context, ayah.numberInSurah)],
                      style: getBoldStyle(context: context, fontSize: 16.sp),
                    ),
                    CustomText(
                      text: TextManager.surahName,
                      args: [isArabic ? surahName : surahEnglishName],
                      style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.grey),
                    ),
                  ],
                ),
              ),
              RoundIconButton(
                icon: AppIcons.close,
                semanticLabel: TextManager.close,
                backgroundColor: ColorsManager.track,
                iconColor: ColorsManager.darkLight,
                iconSize: 18,
                onPressed: ReaderCubit.get(context).clearSelection,
              ),
            ],
          ),
          verticalSpace(14.h),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ActionsGrid(
                    surahNumber: surahNumber,
                    surahName: isArabic ? surahName : surahEnglishName,
                    ayah: ayah,
                    reflectionTarget: SaveReflectionParams(
                      surahNumber: surahNumber,
                      surahName: surahName,
                      surahEnglishName: surahEnglishName,
                      ayahNumber: ayah.numberInSurah,
                      ayahText: ayah.text,
                      note: '',
                    ),
                  ),
                  MutashabihatBanner(surahNumber: surahNumber, ayahNumber: ayah.numberInSurah),
                  verticalSpace(14.h),
                  BlocProvider(
                    create: (_) => getIt<AyahTranslationCubit>()..load(surahNumber, ayah.numberInSurah),
                    child: const AyahTranslationCard(),
                  ),
                  BlocProvider(
                    create: (_) =>
                        getIt<TafsirCubit>()..init(surahNumber, ayah.numberInSurah, edition: EndPoints.defaultTafsir),
                    child: TafsirPreviewCard(surahNumber: surahNumber, ayahNumber: ayah.numberInSurah),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Six actions: tafsir, listen, copy, share, save and reflect.
class _ActionsGrid extends StatelessWidget {
  final int surahNumber;
  final String surahName;
  final AyahModel ayah;
  final SaveReflectionParams reflectionTarget;

  // Creates the grid.
  const _ActionsGrid({
    required this.surahNumber,
    required this.surahName,
    required this.ayah,
    required this.reflectionTarget,
  });

  // Builds the six action buttons.
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AyahActionButton(
          icon: AppIcons.tafsir,
          label: TextManager.tafsirAction,
          isPrimary: true,
          onTap: () => context.pushNamed(
            PageName.tafsir,
            arguments: TafsirArgs(surahNumber: surahNumber, ayahNumber: ayah.numberInSurah),
          ),
        ),
        AyahActionButton(
          icon: AppIcons.play,
          label: TextManager.listenAction,
          onTap: () => context.pushNamed(
            PageName.player,
            arguments: PlayerArgs(surahNumber: surahNumber, startAyah: ayah.numberInSurah),
          ),
        ),
        AyahActionButton(icon: AppIcons.copy, label: TextManager.copyAction, onTap: () => _copy(context)),
        Builder(
          builder: (buttonContext) => AyahActionButton(
            icon: AppIcons.share,
            label: TextManager.shareAction,
            onTap: () => _share(buttonContext),
          ),
        ),
        BlocBuilder<BookmarksCubit, BookmarksState>(
          builder: (context, state) {
            final saved = state is BookmarksSuccess && state.isSaved(surahNumber, ayah.numberInSurah);
            return AyahActionButton(
              icon: saved ? AppIcons.bookmarkFilled : AppIcons.bookmark,
              label: saved ? TextManager.savedAction : TextManager.saveAction,
              onTap: () => ReaderCubit.get(context).toggleBookmark(surahNumber, ayah.numberInSurah),
            );
          },
        ),
        ReflectActionButton(target: reflectionTarget),
      ],
    );
  }

  // Returns the ayah text with its reference.
  String get _shareText =>
      '﴿${ayah.text}﴾\n${TextManager.surahAyahRef.tr(args: [surahName, ayah.numberInSurah.toString()])}';

  // Copies the ayah to the clipboard and confirms with a snack bar.
  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: _shareText));
    if (!context.mounted) return;
    context.showSnack(CustomText(
      text: TextManager.copied,
      style: getMediumStyle(context: context, color: ColorsManager.white),
    ));
  }

  // Opens the system share sheet with the ayah.
  void _share(BuildContext context) => shareText(context, _shareText);
}
