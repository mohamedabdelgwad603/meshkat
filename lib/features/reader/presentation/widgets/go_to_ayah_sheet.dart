import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/dismiss_keyboard.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/core/utills/widgets/star_number_badge.dart';
import 'package:mishkat/features/hifz/presentation/widgets/hifz_surah_picker_sheet.dart';
import 'package:mishkat/features/reader/data/models/mushaf_surah_model.dart';

// Opens the go-to-ayah sheet and returns the surah and ayah the user chose, or null when dismissed.
Future<({int surah, int ayah})?> showGoToAyahSheet(
  BuildContext context, {
  required List<MushafSurahModel> surahs,
  required int initialSurah,
}) {
  return showModalBottomSheet<({int surah, int ayah})>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: ColorsManager.surface,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28.r))),
    builder: (_) => GoToAyahSheet(surahs: surahs, initialSurah: initialSurah),
  );
}

// Sheet with a surah picker, an ayah number box and a go button.
class GoToAyahSheet extends StatefulWidget {
  final List<MushafSurahModel> surahs;
  final int initialSurah;

  // Creates the sheet opened on the given surah.
  const GoToAyahSheet({super.key, required this.surahs, required this.initialSurah});

  // Creates the sheet state.
  @override
  State<GoToAyahSheet> createState() => _GoToAyahSheetState();
}

// Holds the chosen surah and the typed ayah number.
class _GoToAyahSheetState extends State<GoToAyahSheet> {
  final TextEditingController _ayahController = TextEditingController();
  late MushafSurahModel _surah =
      widget.surahs.firstWhere((s) => s.number == widget.initialSurah, orElse: () => widget.surahs.first);

  // Releases the text controller.
  @override
  void dispose() {
    _ayahController.dispose();
    super.dispose();
  }

  // Returns the typed ayah number when it exists in the chosen surah, accepting Arabic-Indic digits too.
  int? get _ayah {
    final digits = _ayahController.text.trim().replaceAllMapped(
          RegExp('[٠-٩۰-۹]'),
          (m) => '${(m[0]!.codeUnitAt(0) - 0x0660) % 0x90}',
        );
    final value = int.tryParse(digits);
    if (value == null || value < 1 || value > _surah.ayahCount) return null;
    return value;
  }

  // Opens the surah list and keeps the picked surah, clearing a number that no longer fits it.
  Future<void> _pickSurah() async {
    dismissKeyboard();
    final picked = await showHifzSurahPicker(context, surahs: widget.surahs, selected: _surah.number);
    if (picked == null || !mounted) return;
    setState(() {
      _surah = picked;
      if (_ayah == null) _ayahController.clear();
    });
  }

  // Closes the sheet with the chosen surah and ayah, or the surah's first ayah when no number was typed.
  void _go() {
    final ayah = _ayahController.text.trim().isEmpty ? 1 : _ayah;
    if (ayah == null) return;
    context.pop((surah: _surah.number, ayah: ayah));
  }

  // Builds the title, the two fields and the go button.
  @override
  Widget build(BuildContext context) {
    final canGo = _ayahController.text.trim().isEmpty || _ayah != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, MediaQuery.viewInsetsOf(context).bottom + 24.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomText(
            text: TextManager.goToAyahTitle,
            style: getBoldStyle(context: context, fontSize: 18.sp, color: ColorsManager.primaryText),
          ),
          verticalSpace(16.h),
          const _GoToAyahLabel(text: TextManager.goToAyahSurah),
          verticalSpace(6.h),
          _SurahField(surah: _surah, onTap: _pickSurah),
          verticalSpace(14.h),
          const _GoToAyahLabel(text: TextManager.goToAyahNumber),
          verticalSpace(6.h),
          _AyahNumberField(
            controller: _ayahController,
            ayahCount: _surah.ayahCount,
            hasError: !canGo,
            onChanged: () => setState(() {}),
            onSubmitted: _go,
          ),
          verticalSpace(20.h),
          FilledButton(
            onPressed: canGo ? _go : null,
            style: FilledButton.styleFrom(
              backgroundColor: ColorsManager.primary,
              disabledBackgroundColor: ColorsManager.greyLight,
              padding: EdgeInsets.symmetric(vertical: 14.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
            ),
            child: CustomText(
              text: TextManager.goToAyahGo,
              style: getSemiBoldStyle(context: context, fontSize: 16.sp, color: ColorsManager.white),
            ),
          ),
        ],
      ),
    );
  }
}

// Small grey label above a field.
class _GoToAyahLabel extends StatelessWidget {
  final String text;

  // Creates the label.
  const _GoToAyahLabel({required this.text});

  // Builds the label text.
  @override
  Widget build(BuildContext context) {
    return CustomText(
      text: text,
      style: getMediumStyle(context: context, fontSize: 13.sp, color: ColorsManager.grey),
    );
  }
}

// Tappable box showing the chosen surah's number and name, opening the surah list.
class _SurahField extends StatelessWidget {
  final MushafSurahModel surah;
  final VoidCallback onTap;

  // Creates the field.
  const _SurahField({required this.surah, required this.onTap});

  // Builds the box with the star badge, the name and a chevron.
  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    return Material(
      color: ColorsManager.greyBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
        side: BorderSide(color: ColorsManager.greyLight),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          child: Row(
            children: [
              StarNumberBadge(number: surah.number),
              horizontalSpace(10.w),
              Expanded(
                child: CustomText(
                  text: isArabic ? surah.shortName : surah.englishName,
                  translate: false,
                  maxLines: 1,
                  style: getSemiBoldStyle(context: context, fontSize: 15.sp, color: ColorsManager.primaryText),
                ),
              ),
              Icon(AppIcons.expand, size: 18.r, color: ColorsManager.grey),
            ],
          ),
        ),
      ),
    );
  }
}

// Number box for the ayah, hinting the surah's valid range and turning red when the number is out of it.
class _AyahNumberField extends StatelessWidget {
  final TextEditingController controller;
  final int ayahCount;
  final bool hasError;
  final VoidCallback onChanged;
  final VoidCallback onSubmitted;

  // Creates the field.
  const _AyahNumberField({
    required this.controller,
    required this.ayahCount,
    required this.hasError,
    required this.onChanged,
    required this.onSubmitted,
  });

  // Builds the text field with the range hint.
  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16.r),
      borderSide: BorderSide(color: hasError ? ColorsManager.red : ColorsManager.greyLight),
    );
    return TextField(
      controller: controller,
      autofocus: true,
      onTapOutside: dismissKeyboard,
      onChanged: (_) => onChanged(),
      onSubmitted: (_) => onSubmitted(),
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.go,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩۰-۹]')), LengthLimitingTextInputFormatter(3)],
      style: getSemiBoldStyle(context: context, fontSize: 16.sp),
      decoration: InputDecoration(
        hintText: TextManager.goToAyahRange.tr(context: context, args: [localizedDigits(context, ayahCount)]),
        hintStyle: getRegularStyle(context: context, fontSize: 15.sp, color: ColorsManager.grey),
        filled: true,
        fillColor: ColorsManager.greyBackground,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: hasError ? ColorsManager.red : ColorsManager.secondry, width: 1.4),
        ),
      ),
    );
  }
}
