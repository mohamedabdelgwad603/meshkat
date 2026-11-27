import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/core/utills/widgets/ornaments.dart';

// Section heading set in a cartouche, like the surah headings of a printed mushaf.
class CartoucheTitle extends StatelessWidget {
  final String title;

  // Creates the heading for the given translation key.
  const CartoucheTitle({super.key, required this.title});

  // Builds the framed band with the title in the middle.
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40.h,
      child: CustomPaint(
        painter: const _CartouchePainter(),
        child: Center(
          child: CustomText(
            text: title,
            style: getBoldStyle(
              context: context,
              fontSize: 17.sp,
              color: ColorsManager.primary,
              fontFamily: FontManager.heading,
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

// Paints the cartouche: a pale fill, a gold outline, a finer inner outline and a lozenge at each end.
class _CartouchePainter extends CustomPainter {
  // Creates the painter.
  const _CartouchePainter();

  // Draws the shape from back to front.
  @override
  void paint(Canvas canvas, Size size) {
    final outer = cartouchePath(Rect.fromLTWH(0.6, 0.6, size.width - 1.2, size.height - 1.2));
    canvas.drawPath(outer, Paint()..color = ColorsManager.surface);
    canvas.drawPath(
      outer,
      Paint()
        ..color = ColorsManager.goldBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
    canvas.drawPath(
      cartouchePath(Rect.fromLTWH(5, 4, size.width - 10, size.height - 8)),
      Paint()
        ..color = ColorsManager.goldBorder.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6,
    );
    final fill = Paint()..color = ColorsManager.secondry;
    final y = size.height / 2;
    for (final x in [size.height * 0.55, size.width - size.height * 0.55]) {
      canvas.drawPath(
        Path()
          ..moveTo(x, y - 4)
          ..lineTo(x + 3, y)
          ..lineTo(x, y + 4)
          ..lineTo(x - 3, y)
          ..close(),
        fill,
      );
    }
  }

  // The shape never changes.
  @override
  bool shouldRepaint(covariant _CartouchePainter oldDelegate) => false;
}
