import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/state_message_view.dart';
import 'package:mishkat/features/language/presentation/cubit/language_cubit.dart';
import 'package:mishkat/features/language/presentation/cubit/language_state.dart';
import 'package:mishkat/features/language/presentation/widgets/language_header.dart';
import 'package:mishkat/features/language/presentation/widgets/language_list.dart';
import 'package:mishkat/features/language/presentation/widgets/language_search_field.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_times_top_bar.dart';

// Language page: a welcome header on first launch or a back bar from the settings, the search box and the list.
class LanguageBody extends StatelessWidget {
  final bool firstLaunch;

  // Creates the body.
  const LanguageBody({super.key, required this.firstLaunch});

  // Builds the header, the search box and the list for the current state.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManager.greyBackground,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (firstLaunch) const LanguageHeader() else const PrayerTimesTopBar(title: TextManager.languageTitle),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 8.h),
              child: const LanguageSearchField(),
            ),
            verticalSpace(4.h),
            Expanded(
              child: BlocBuilder<LanguageCubit, LanguageState>(
                builder: (context, state) {
                  if (state is LanguageError) {
                    return StateMessageView(message: state.message, onRetry: LanguageCubit.get(context).load);
                  }
                  if (state is! LanguageSuccess) return const Center(child: CircularProgressIndicator());
                  return LanguageList(state: state, firstLaunch: firstLaunch);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
