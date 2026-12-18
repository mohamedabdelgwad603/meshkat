import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/text_manager.dart';

// Download control at the end of a recording row: a download arrow, a progress ring with a stop mark that cancels while saving, or a gold check once saved.
class ClassicDownloadButton extends StatelessWidget {
  final bool isDownloaded;
  final double? progress;
  final VoidCallback onDownload;
  final VoidCallback onDelete;
  final VoidCallback onCancel;

  // Creates the control.
  const ClassicDownloadButton({
    super.key,
    required this.isDownloaded,
    required this.progress,
    required this.onDownload,
    required this.onDelete,
    required this.onCancel,
  });

  // Builds the control for the recording's download state.
  @override
  Widget build(BuildContext context) {
    final label = isDownloaded
        ? TextManager.classicDownloaded
        : progress != null
            ? TextManager.classicCancelDownload
            : TextManager.classicDownload;
    return Tooltip(
      message: label.tr(context: context),
      child: InkResponse(
        onTap: progress != null ? onCancel : (isDownloaded ? onDelete : onDownload),
        radius: 22.r,
        child: SizedBox.square(
          dimension: 40.r,
          child: Center(child: progress != null ? _ProgressRing(value: progress!, label: label) : _icon(context, label)),
        ),
      ),
    );
  }

  // Returns the arrow or the check icon with its spoken label.
  Widget _icon(BuildContext context, String label) => Icon(
        isDownloaded ? AppIcons.checkCircle : AppIcons.download,
        size: 20.r,
        color: isDownloaded ? ColorsManager.secondry : ColorsManager.mutedOnDark,
        semanticLabel: label.tr(context: context),
      );
}

// Gold ring that fills as a recording downloads, with a small stop mark in its middle to cancel.
class _ProgressRing extends StatelessWidget {
  final double value;
  final String label;

  // Creates the ring.
  const _ProgressRing({required this.value, required this.label});

  // Builds the ring, spinning until the size of the file is known, around the stop mark.
  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 24.r,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CircularProgressIndicator(
              value: value > 0 ? value : null,
              strokeWidth: 2.2,
              color: ColorsManager.secondry,
              backgroundColor: ColorsManager.whiteBorder,
            ),
          ),
          Icon(AppIcons.stop, size: 10.r, color: ColorsManager.secondry, semanticLabel: label.tr(context: context)),
        ],
      ),
    );
  }
}
