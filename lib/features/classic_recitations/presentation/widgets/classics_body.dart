import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/state_message_view.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_reciter_model.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_track_model.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_recitations_cubit.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_recitations_state.dart';
import 'package:mishkat/features/classic_recitations/presentation/widgets/classic_download_error_listener.dart';
import 'package:mishkat/features/classic_recitations/presentation/widgets/classic_mini_player.dart';
import 'package:mishkat/features/classic_recitations/presentation/widgets/classic_source_note.dart';
import 'package:mishkat/features/classic_recitations/presentation/widgets/classic_track_list.dart';
import 'package:mishkat/features/classic_recitations/presentation/widgets/classics_hero.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_times_top_bar.dart';
import 'package:mishkat/features/quran_radio/presentation/widgets/quran_radio_backdrop_painter.dart';
import 'package:skeletonizer/skeletonizer.dart';

// Timeless recitations page on the radio's dark backdrop: the header, the chosen sheikh's recordings and the player.
class ClassicsBody extends StatelessWidget {
  // Creates the body.
  const ClassicsBody({super.key});

  // Builds placeholder data shaped like the real page for the loading state.
  static ClassicRecitationsSuccess placeholder() {
    final sample = ClassicReciterModel.dummy();
    final reciter = ClassicReciterModel(
      id: sample.id,
      nameAr: sample.nameAr,
      nameEn: sample.nameEn,
      tracks: [
        ...sample.tracks,
        for (final kind in [ClassicTrackKind.ibtihal, ClassicTrackKind.adhan, ClassicTrackKind.contemporary])
          ClassicTrackModel(
              id: kind.name, kind: kind, titleAr: '', titleEn: '', surahs: const [], url: '', seconds: 0, source: ''),
      ],
    );
    return ClassicRecitationsSuccess(
      reciters: List.filled(5, reciter),
      reciterIndex: 0,
      kind: ClassicTrackKind.recitation,
    );
  }

  // Builds the page for the current state over one dark backdrop that fills the whole screen.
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
                  child: CustomPaint(painter: QuranRadioBackdropPainter(glowAt: Alignment(0, -0.75))),
                ),
              ),
            ),
            ClassicDownloadErrorListener(
              child: BlocBuilder<ClassicRecitationsCubit, ClassicRecitationsState>(
              builder: (context, state) {
                if (state is ClassicRecitationsError) {
                  return SafeArea(
                    child: Column(
                      children: [
                        const PrayerTimesTopBar(title: TextManager.classicsTitle, onDark: true),
                        Expanded(
                          child: StateMessageView(
                            message: state.message,
                            textColor: ColorsManager.white,
                            onRetry: ClassicRecitationsCubit.get(context).load,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                final loading = state is! ClassicRecitationsSuccess;
                final data = loading ? placeholder() : state;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: CustomScrollView(
                        physics: loading ? const NeverScrollableScrollPhysics() : null,
                        slivers: [
                          SliverToBoxAdapter(child: ClassicsHero(state: data, loading: loading)),
                          SliverToBoxAdapter(child: verticalSpace(8.h)),
                          Skeletonizer.sliver(
                            enabled: loading,
                            effect: const ShimmerEffect(
                              baseColor: ColorsManager.whiteBorder,
                              highlightColor: ColorsManager.goldOverlay,
                            ),
                            child: ClassicTrackList(state: data),
                          ),
                          SliverToBoxAdapter(
                            child: loading ? verticalSpace(24.h) : ClassicSourceNote(state: data),
                          ),
                        ],
                      ),
                    ),
                    if (!loading && data.current != null) ClassicMiniPlayer(state: data),
                  ],
                );
              },
            ),
            ),
          ],
        ),
      ),
    );
  }
}
