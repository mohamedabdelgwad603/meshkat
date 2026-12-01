import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/features/language/data/models/app_language_model.dart';
import 'package:mishkat/features/language/presentation/cubit/language_cubit.dart';
import 'package:mishkat/features/language/presentation/cubit/language_state.dart';
import 'package:mishkat/features/language/presentation/widgets/language_tile.dart';

// The matching languages, one tile each; choosing one switches the app and moves on.
class LanguageList extends StatelessWidget {
  final LanguageSuccess state;
  final bool firstLaunch;

  // Creates the list.
  const LanguageList({super.key, required this.state, required this.firstLaunch});

  // Builds the tiles.
  @override
  Widget build(BuildContext context) {
    final languages = state.visible;
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 24.h),
      itemCount: languages.length,
      separatorBuilder: (_, __) => verticalSpace(8.h),
      itemBuilder: (_, i) => LanguageTile(
        language: languages[i],
        selected: state.selection.chosen && languages[i].code == state.selection.languageCode,
        onTap: () => _choose(context, languages[i]),
      ),
    );
  }

  // Saves the language, switches the interface, then opens the app on first launch or goes back otherwise.
  Future<void> _choose(BuildContext context, AppLanguageModel language) async {
    final chosen = await LanguageCubit.get(context).selectLanguage(language);
    if (chosen == null || !context.mounted) return;
    await context.setLocale(Locale(chosen.interfaceCode));
    if (!context.mounted) return;
    if (firstLaunch) {
      context.pushNamedAndRemoveUntil(PageName.mainLayout, predicate: (_) => false);
    } else {
      context.pop();
    }
  }
}
