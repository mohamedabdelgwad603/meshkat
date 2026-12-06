import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_recitations_state.dart';

// Small line under the list naming the sites the shown recordings stream from.
class ClassicSourceNote extends StatelessWidget {
  final ClassicRecitationsSuccess state;

  // Creates the note.
  const ClassicSourceNote({super.key, required this.state});

  // Builds the centred source line.
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
      child: CustomText(
        text: TextManager.classicsSource,
        args: [state.reciter.sourcesOf(state.kind).join(' · ')],
        textAlign: TextAlign.center,
        style: getRegularStyle(context: context, fontSize: 11.sp, color: ColorsManager.mutedOnDark),
      ),
    );
  }
}
