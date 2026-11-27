import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/navigation/app_navigator.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_message_cubit.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_message_state.dart';
import 'package:mishkat/core/utills/app_icons.dart';

// Opens the morning message shown after marking Fajr: a verse or hadith with its source and a link to the adhkar.
Future<void> showFajrMorningSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: ColorsManager.surface,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(10.r))),
    builder: (_) => BlocProvider(create: (_) => getIt<FajrMessageCubit>()..load(), child: const FajrMorningSheet()),
  );
}

// Sheet with the congratulation, the message and the morning adhkar button.
class FajrMorningSheet extends StatelessWidget {
  // Creates the sheet.
  const FajrMorningSheet({super.key});

  // Builds the sheet.
  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomText(
              text: TextManager.fajrMorningTitle,
              textAlign: TextAlign.center,
              style: getBoldStyle(
                  context: context, fontSize: 20.sp, color: ColorsManager.primary, fontFamily: FontManager.heading),
            ),
            verticalSpace(16.h),
            BlocBuilder<FajrMessageCubit, FajrMessageState>(
              builder: (context, state) {
                if (state is! FajrMessageSuccess) return SizedBox(height: 80.h);
                final message = state.message;
                return Container(
                  padding: EdgeInsets.all(16.r),
                  decoration:
                      BoxDecoration(color: ColorsManager.primaryLight, borderRadius: BorderRadius.circular(8.r)),
                  child: Column(
                    children: [
                      CustomText(
                        text: message.isVerse ? message.text : '«${message.text}»',
                        translate: false,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: message.isVerse
                            ? getRegularStyle(
                                context: context,
                                fontSize: 20.sp,
                                height: 2,
                                color: ColorsManager.primary,
                                fontFamily: FontManager.quran)
                            : getSemiBoldStyle(
                                context: context, fontSize: 16.sp, height: 1.8, color: ColorsManager.primary),
                      ),
                      verticalSpace(8.h),
                      CustomText(
                        text: localizedDigits(context, message.source(isArabic)),
                        translate: false,
                        style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.secondryDark),
                      ),
                    ],
                  ),
                );
              },
            ),
            verticalSpace(16.h),
            FilledButton.icon(
              onPressed: () {
                context.pop();
                appNavigatorKey.currentContext?.pushNamed(PageName.adhkar);
              },
              style: FilledButton.styleFrom(
                  backgroundColor: ColorsManager.primary, minimumSize: Size(0, 50.h), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r))),
              icon: Icon(AppIcons.sun, size: 20.r, color: ColorsManager.secondry),
              label: CustomText(
                  text: TextManager.fajrOpenAdhkar, style: getBoldStyle(context: context, color: ColorsManager.white)),
            ),
          ],
        ),
      ),
    );
  }
}
