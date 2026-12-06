import 'package:flutter/material.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/round_icon_button.dart';
import 'package:mishkat/features/app_theme/presentation/cubit/app_theme_cubit.dart';

// Header button that switches between the light and dark schemes, showing the scheme it switches to.
class HomeThemeButton extends StatelessWidget {
  // Creates the button.
  const HomeThemeButton({super.key});

  // Builds a moon in light mode and a sun in dark mode.
  @override
  Widget build(BuildContext context) {
    final cubit = AppThemeCubit.get(context);
    return RoundIconButton(
      icon: cubit.isDark ? AppIcons.sun : AppIcons.moon,
      semanticLabel: cubit.isDark ? TextManager.lightMode : TextManager.darkMode,
      iconColor: ColorsManager.secondry,
      backgroundColor: ColorsManager.whiteOverlay,
      borderColor: ColorsManager.goldBorder,
      size: 40,
      onPressed: cubit.toggle,
    );
  }
}
