import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';

// Round monogram for a sheikh: the first letter of his family name in gold on deep green, or dark on gold when chosen.
class ClassicArtistAvatar extends StatelessWidget {
  final String name;
  final double size;
  final bool highlighted;

  // Creates the monogram; highlighted fills it with gold.
  const ClassicArtistAvatar({super.key, required this.name, required this.size, this.highlighted = false});

  // Returns the first letter of the family name, skipping the article "al-" in Arabic or English.
  static String initialOf(String name) {
    final last = name.trim().split(RegExp(r'\s+')).last;
    final bare = last.replaceFirst(RegExp(r'^(ال|al-|el-)', caseSensitive: false), '');
    return (bare.isEmpty ? last : bare).characters.first.toUpperCase();
  }

  // Builds the circle and the letter.
  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: highlighted
              ? const [ColorsManager.windowLight, ColorsManager.secondry]
              : const [ColorsManager.brandDeep, ColorsManager.primaryMiddle],
        ),
        border: Border.all(color: highlighted ? ColorsManager.windowLight : ColorsManager.goldBorder),
      ),
      child: CustomText(
        text: initialOf(name),
        translate: false,
        style: getBoldStyle(
          context: context,
          fontSize: size * 0.42,
          color: highlighted ? ColorsManager.primaryMiddle : ColorsManager.secondry,
          fontFamily: FontManager.heading,
          height: 1.1,
        ),
      ),
    );
  }

  // Returns a ready-sized monogram for the player.
  static Widget small({required String name}) => ClassicArtistAvatar(name: name, size: 40.r);
}
