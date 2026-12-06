import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';

// Asks the user to confirm removing saved recordings and returns true when confirmed; all covers every download.
Future<bool> showClassicDeleteDownloadDialog(BuildContext context, {bool all = false}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => ClassicDeleteDownloadDialog(all: all),
  );
  return confirmed ?? false;
}

// Confirmation dialog shown before one saved recording, or all of them, are removed from the device.
class ClassicDeleteDownloadDialog extends StatelessWidget {
  final bool all;

  // Creates the dialog.
  const ClassicDeleteDownloadDialog({super.key, this.all = false});

  // Builds the title, explanation and the cancel and delete actions.
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: ColorsManager.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      title: CustomText(
        text: all ? TextManager.classicDeleteAllDownloadsTitle : TextManager.classicDeleteDownloadTitle,
        style: getBoldStyle(context: context, fontSize: 17.sp),
      ),
      content: CustomText(
        text: all ? TextManager.classicDeleteAllDownloadsBody : TextManager.classicDeleteDownloadBody,
        style: getRegularStyle(context: context, fontSize: 14.sp, color: ColorsManager.grey, height: 1.6),
      ),
      actions: [
        TextButton(
          onPressed: () => context.pop(false),
          child: CustomText(
            text: TextManager.cancel,
            style: getSemiBoldStyle(context: context, color: ColorsManager.grey),
          ),
        ),
        TextButton(
          onPressed: () => context.pop(true),
          child: CustomText(
            text: all ? TextManager.classicDeleteAll : TextManager.classicDeleteDownload,
            style: getSemiBoldStyle(context: context, color: ColorsManager.red),
          ),
        ),
      ],
    );
  }
}
