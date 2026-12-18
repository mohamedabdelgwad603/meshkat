import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_recitations_cubit.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_recitations_state.dart';
import 'package:mishkat/features/classic_recitations/presentation/widgets/classic_delete_download_dialog.dart';
import 'package:mishkat/features/classic_recitations/presentation/widgets/classic_track_tile.dart';

// The chosen sheikh's recordings of the open section, as rows on one translucent rounded sheet.
class ClassicTrackList extends StatelessWidget {
  final ClassicRecitationsSuccess state;

  // Creates the list.
  const ClassicTrackList({super.key, required this.state});

  // Builds the sheet with a hairline between rows.
  @override
  Widget build(BuildContext context) {
    final tracks = state.tracks;
    final isArabic = context.locale.languageCode == 'ar';
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      sliver: DecoratedSliver(
        decoration: BoxDecoration(
          color: ColorsManager.whiteOverlay,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: ColorsManager.whiteBorder),
        ),
        sliver: SliverList.separated(
          itemCount: tracks.length,
          separatorBuilder: (_, __) => Divider(
            height: 1,
            thickness: 1,
            indent: 56.w,
            endIndent: 16.w,
            color: ColorsManager.whiteBorder,
          ),
          itemBuilder: (context, i) {
            final track = tracks[i];
            final isCurrent = track == state.current;
            final cubit = ClassicRecitationsCubit.get(context);
            return ClassicTrackTile(
              track: track,
              number: i + 1,
              isCurrent: isCurrent,
              isPlaying: isCurrent && state.isPlaying,
              isDownloaded: state.downloaded.contains(track.id),
              downloadProgress: state.progress[track.id],
              onDownload: () => cubit.download(track),
              onCancelDownload: () => cubit.cancelDownload(track),
              onDelete: () async {
                if (await showClassicDeleteDownloadDialog(context)) await cubit.deleteDownload(track);
              },
              onTap: () => ClassicRecitationsCubit.get(context).playAt(
                i,
                album: TextManager.classicsTitle.tr(context: context),
                artist: '${TextManager.classicsSheikh.tr(context: context)} ${state.reciter.name(isArabic)}',
                isArabic: isArabic,
              ),
            );
          },
        ),
      ),
    );
  }
}
