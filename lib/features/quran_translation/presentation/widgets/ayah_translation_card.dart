import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/quran_translation/data/models/ayah_translation_model.dart';
import 'package:mishkat/features/quran_translation/presentation/cubit/ayah_translation_cubit.dart';
import 'package:mishkat/features/quran_translation/presentation/cubit/ayah_translation_state.dart';
import 'package:mishkat/features/quran_translation/presentation/widgets/ayah_translation_footnotes.dart';
import 'package:mishkat/features/quran_translation/presentation/widgets/ayah_translation_source.dart';
import 'package:skeletonizer/skeletonizer.dart';

// The selected ayah's meaning in the user's language from QuranEnc.com, with footnotes and its source; nothing for Arabic.
class AyahTranslationCard extends StatelessWidget {
  // Creates the card.
  const AyahTranslationCard({super.key});

  // Builds the card for the current state.
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AyahTranslationCubit, AyahTranslationState>(
      builder: (context, state) {
        if (state is AyahTranslationInitial) return const SizedBox.shrink();
        return Padding(
          padding: EdgeInsets.only(bottom: 14.h),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: ColorsManager.greyBackground,
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(color: ColorsManager.divider),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomText(
                  text: TextManager.translationTitle,
                  style: getSemiBoldStyle(context: context, fontSize: 12.sp, color: ColorsManager.secondryDark),
                ),
                verticalSpace(6.h),
                if (state is AyahTranslationError) ...[
                  CustomText(
                    text: state.message,
                    style: getRegularStyle(context: context, fontSize: 13.sp, color: ColorsManager.grey),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: AyahTranslationCubit.get(context).retry,
                      child: CustomText(
                        text: TextManager.retry,
                        style: getSemiBoldStyle(context: context, fontSize: 13.sp, color: ColorsManager.primaryText),
                      ),
                    ),
                  ),
                ] else
                  _TranslationBody(state: state),
              ],
            ),
          ),
        );
      },
    );
  }
}

// The translation text, its footnotes and its source, or a placeholder while loading.
class _TranslationBody extends StatelessWidget {
  final AyahTranslationState state;

  // Creates the body.
  const _TranslationBody({required this.state});

  // Builds the text in the translation's own direction.
  @override
  Widget build(BuildContext context) {
    final success = state is AyahTranslationSuccess ? state as AyahTranslationSuccess : null;
    final translation = success?.translation ?? AyahTranslationModel.dummy();
    final direction = (success?.edition.rtl ?? false) ? TextDirection.rtl : TextDirection.ltr;
    return Skeletonizer(
      enabled: success == null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomText(
            text: translation.text,
            translate: false,
            textDirection: direction,
            style: getRegularStyle(context: context, fontSize: 15.sp, height: 1.7),
          ),
          if (translation.footnotes.trim().isNotEmpty)
            AyahTranslationFootnotes(footnotes: translation.footnotes, direction: direction),
          if (success != null) ...[
            verticalSpace(10.h),
            AyahTranslationSource(edition: success.edition),
          ],
        ],
      ),
    );
  }
}
