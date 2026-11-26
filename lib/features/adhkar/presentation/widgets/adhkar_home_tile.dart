import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/core/utills/widgets/feature_card_frame.dart';
import 'package:mishkat/core/utills/widgets/feature_icon_badge.dart';
import 'package:mishkat/features/adhkar/data/requests_params/adhkar_params.dart';
import 'package:mishkat/features/adhkar/presentation/widgets/adhkar_scene_painter.dart';

// Home card that opens one adhkar page over a painted scene of its time: icon, title and a short hint.
class AdhkarHomeTile extends StatelessWidget {
  final AdhkarKind kind;
  final IconData icon;
  final String title;
  final String hint;
  final VoidCallback onTap;

  // Creates the tile.
  const AdhkarHomeTile({
    super.key,
    required this.kind,
    required this.icon,
    required this.title,
    required this.hint,
    required this.onTap,
  });

  // Builds the scene with the icon badge on top and the title and hint at the bottom.
  @override
  Widget build(BuildContext context) {
    return FeatureCardFrame(
      height: 132.h,
      onTap: onTap,
      background: AdhkarScenePainter(kind: kind, textDirection: Directionality.of(context)),
      child: Padding(
        padding: EdgeInsets.all(14.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FeatureIconBadge(icon: icon),
            const Spacer(),
            CustomText(
              text: title,
              maxLines: 1,
              style: getBoldStyle(context: context, fontSize: 14.sp, color: ColorsManager.white),
            ),
            verticalSpace(2.h),
            CustomText(
              text: hint,
              maxLines: 1,
              style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.mutedOnDark),
            ),
          ],
        ),
      ),
    );
  }
}
