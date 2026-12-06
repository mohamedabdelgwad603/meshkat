import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_recitations_state.dart';
import 'package:mishkat/features/classic_recitations/presentation/widgets/classic_artist_header.dart';
import 'package:mishkat/features/classic_recitations/presentation/widgets/classic_artist_rail.dart';
import 'package:mishkat/features/classic_recitations/presentation/widgets/classic_section_tabs.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_times_top_bar.dart';
import 'package:skeletonizer/skeletonizer.dart';

// Header on the dark page backdrop: the back bar, the section tabs, the sheikhs of the open section and the chosen one's name.
class ClassicsHero extends StatelessWidget {
  final ClassicRecitationsSuccess state;
  final bool loading;

  // Creates the header; while loading, the sheikhs and name show as shimmering placeholders.
  const ClassicsHero({super.key, required this.state, this.loading = false});

  // Builds the header's content straight on the page backdrop.
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top, bottom: 14.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PrayerTimesTopBar(title: TextManager.classicsTitle, onDark: true),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: ClassicSectionTabs(state: state),
          ),
          Skeletonizer(
            enabled: loading,
            effect: const ShimmerEffect(baseColor: ColorsManager.whiteBorder, highlightColor: ColorsManager.goldOverlay),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                verticalSpace(6.h),
                ClassicArtistRail(state: state),
                verticalSpace(8.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: ClassicArtistHeader(state: state),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
