import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_times_top_bar.dart';
import 'package:mishkat/features/quran_radio/presentation/widgets/quran_radio_backdrop_painter.dart';
import 'package:mishkat/features/quran_radio/presentation/widgets/quran_radio_player.dart';
import 'package:mishkat/features/quran_radio/presentation/widgets/quran_radio_source_note.dart';
import 'package:mishkat/features/quran_radio/presentation/widgets/quran_radio_station_title.dart';

// Radio page: the station's name, the large play button with its status, and the source note, on a dark backdrop.
class QuranRadioBody extends StatelessWidget {
  // Creates the body.
  const QuranRadioBody({super.key});

  // Builds the backdrop under the page's content.
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: ColorsManager.primaryMiddle,
        body: Stack(
          children: [
            const Positioned.fill(
              child: RepaintBoundary(
                child: ExcludeSemantics(
                  child: CustomPaint(painter: QuranRadioBackdropPainter(glowAt: Alignment(0, 0.1))),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const PrayerTimesTopBar(title: TextManager.radioLiveBroadcast, onDark: true),
                  const Spacer(),
                  const QuranRadioStationTitle(),
                  verticalSpace(44.h),
                  const QuranRadioPlayer(),
                  const Spacer(),
                  Padding(
                    padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 16.h),
                    child: const QuranRadioSourceNote(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
