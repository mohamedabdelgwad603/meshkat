import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

// Renders the widget under the given repaint boundary to a PNG and opens the share sheet with it and a text.
Future<void> shareBoundaryImage(BuildContext context, GlobalKey boundaryKey,
    {required String fileName, String? text}) async {
  final boundary = boundaryKey.currentContext?.findRenderObject();
  if (boundary is! RenderRepaintBoundary) return;
  final image = await boundary.toImage(pixelRatio: 3);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  if (bytes == null) return;
  final file = File('${(await getTemporaryDirectory()).path}/$fileName.png');
  await file.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
  if (!context.mounted) return;
  final box = context.findRenderObject();
  final origin = box is RenderBox && box.hasSize ? box.localToGlobal(Offset.zero) & box.size : null;
  await SharePlus.instance
      .share(ShareParams(files: [XFile(file.path, mimeType: 'image/png')], text: text, sharePositionOrigin: origin));
}
