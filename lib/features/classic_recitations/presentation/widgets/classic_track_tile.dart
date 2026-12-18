import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_track_model.dart';
import 'package:mishkat/features/classic_recitations/presentation/widgets/classic_download_button.dart';
import 'package:mishkat/features/classic_recitations/presentation/widgets/classic_playing_bars.dart';
import 'package:mishkat/features/classic_recitations/presentation/widgets/classic_time_text.dart';

// One recording row: its number, or moving bars on a soft gold tint when it is the one playing, its title, its length and its download control.
class ClassicTrackTile extends StatelessWidget {
  final ClassicTrackModel track;
  final int number;
  final bool isCurrent;
  final bool isPlaying;
  final bool isDownloaded;
  final double? downloadProgress;
  final VoidCallback onTap;
  final VoidCallback onDownload;
  final VoidCallback onDelete;
  final VoidCallback onCancelDownload;

  // Creates the row.
  const ClassicTrackTile({
    super.key,
    required this.track,
    required this.number,
    required this.isCurrent,
    required this.isPlaying,
    required this.isDownloaded,
    required this.downloadProgress,
    required this.onTap,
    required this.onDownload,
    required this.onDelete,
    required this.onCancelDownload,
  });

  // Builds the row.
  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    return Material(
      color: isCurrent ? ColorsManager.goldOverlay : ColorsManager.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(16.w, 6.h, 8.w, 6.h),
          child: Row(
            children: [
              SizedBox(
                width: 28.w,
                child: Center(
                  child: isCurrent
                      ? ClassicPlayingBars(playing: isPlaying)
                      : CustomText(
                          text: localizedDigits(context, number),
                          translate: false,
                          style: getRegularStyle(context: context, fontSize: 13.sp, color: ColorsManager.mutedOnDark),
                        ),
                ),
              ),
              horizontalSpace(12.w),
              Expanded(
                child: CustomText(
                  text: track.title(isArabic),
                  translate: false,
                  maxLines: 2,
                  style: isCurrent
                      ? getSemiBoldStyle(context: context, fontSize: 14.sp, color: ColorsManager.secondry)
                      : getMediumStyle(context: context, fontSize: 14.sp, color: ColorsManager.white),
                ),
              ),
              if (track.seconds > 0) ...[
                horizontalSpace(12.w),
                ClassicTimeText(
                  duration: Duration(seconds: track.seconds),
                  style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.mutedOnDark),
                ),
              ],
              horizontalSpace(4.w),
              ClassicDownloadButton(
                isDownloaded: isDownloaded,
                progress: downloadProgress,
                onDownload: onDownload,
                onDelete: onDelete,
                onCancel: onCancelDownload,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
