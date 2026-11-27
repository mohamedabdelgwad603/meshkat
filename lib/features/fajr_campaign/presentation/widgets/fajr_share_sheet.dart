import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/share_image.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/core/utills/app_icons.dart';

// Opens a preview of a shareable card with a button that shares it as an image, with an optional text.
Future<void> showFajrShareSheet(BuildContext context, {required String fileName, required Widget child, String? text}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: ColorsManager.surface,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(14.r))),
    builder: (_) => FajrShareSheet(fileName: fileName, text: text, child: child),
  );
}

// Preview of the card inside a repaint boundary and the share button.
class FajrShareSheet extends StatelessWidget {
  final String fileName;
  final Widget child;
  final String? text;

  // Creates the sheet; the text is shared alongside the image.
  FajrShareSheet({super.key, required this.fileName, required this.child, this.text});

  final GlobalKey _boundary = GlobalKey();

  // Builds the preview and the button.
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: RepaintBoundary(key: _boundary, child: child)),
            verticalSpace(16.h),
            Builder(
              builder: (buttonContext) => FilledButton.icon(
                onPressed: () => _share(buttonContext),
                style: FilledButton.styleFrom(
                  backgroundColor: ColorsManager.primary,
                  minimumSize: Size(0, 50.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                ),
                icon: Icon(AppIcons.export, size: 20.r, color: ColorsManager.secondry),
                label: CustomText(
                    text: TextManager.fajrShare, style: getBoldStyle(context: context, color: ColorsManager.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Shares the card as an image together with the text.
  Future<void> _share(BuildContext buttonContext) =>
      shareBoundaryImage(buttonContext, _boundary, fileName: fileName, text: text);
}
