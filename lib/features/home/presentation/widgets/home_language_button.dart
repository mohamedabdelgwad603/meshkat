import 'package:flutter/material.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/round_icon_button.dart';

// Header button that opens the interface and translation language list.
class HomeLanguageButton extends StatelessWidget {
  // Creates the button.
  const HomeLanguageButton({super.key});

  // Builds the round translate icon.
  @override
  Widget build(BuildContext context) {
    return RoundIconButton(
      icon: AppIcons.translate,
      semanticLabel: TextManager.language,
      iconColor: ColorsManager.white,
      backgroundColor: ColorsManager.whiteOverlay,
      borderColor: ColorsManager.goldBorder,
      size: 40,
      onPressed: () => context.pushNamed(PageName.language),
    );
  }
}
