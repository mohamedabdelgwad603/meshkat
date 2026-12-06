import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_recitations_cubit.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_recitations_state.dart';
import 'package:mishkat/features/classic_recitations/presentation/widgets/classic_artist_avatar.dart';

// Horizontal row of the sheikhs who have recordings in the open section; the chosen one glows in gold.
class ClassicArtistRail extends StatelessWidget {
  final ClassicRecitationsSuccess state;

  // Creates the rail.
  const ClassicArtistRail({super.key, required this.state});

  // Builds one badge and name per sheikh.
  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final indexes = state.artistIndexes;
    return SizedBox(
      height: 108.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: indexes.length,
        separatorBuilder: (_, __) => horizontalSpace(10.w),
        itemBuilder: (context, i) {
          final index = indexes[i];
          return _ArtistItem(
            name: state.reciters[index].name(isArabic),
            selected: index == state.reciterIndex,
            onTap: () => ClassicRecitationsCubit.get(context).selectReciter(index),
          );
        },
      ),
    );
  }
}

// One sheikh in the rail.
class _ArtistItem extends StatelessWidget {
  final String name;
  final bool selected;
  final VoidCallback onTap;

  // Creates the item.
  const _ArtistItem({required this.name, required this.selected, required this.onTap});

  // Builds the monogram over the name.
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 74.w,
        child: Column(
          children: [
            verticalSpace(8.h),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: EdgeInsets.all(3.r),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: selected
                    ? [BoxShadow(color: ColorsManager.goldOverlay, blurRadius: 18.r, spreadRadius: 2.r)]
                    : const [],
              ),
              child: ClassicArtistAvatar(name: name, size: 54.r, highlighted: selected),
            ),
            verticalSpace(6.h),
            CustomText(
              text: name,
              translate: false,
              maxLines: 2,
              textAlign: TextAlign.center,
              style: selected
                  ? getSemiBoldStyle(context: context, fontSize: 11.sp, color: ColorsManager.white, height: 1.3)
                  : getRegularStyle(context: context, fontSize: 11.sp, color: ColorsManager.mutedOnDark, height: 1.3),
            ),
          ],
        ),
      ),
    );
  }
}
