import 'dart:math' as math;

import 'package:flutter/material.dart';

// Draws a manuscript frame: an outer rule, a finer inner rule and a small filled lozenge in each inner corner.
void paintIlluminatedFrame(Canvas canvas, Rect rect, Color color,
    {double radius = 8, double gap = 3.5, bool lozenges = true}) {
  final outer = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.1;
  final inner = Paint()
    ..color = color.withValues(alpha: color.a * 0.7)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.6;
  final o = rect.deflate(0.55);
  canvas.drawRRect(RRect.fromRectAndRadius(o, Radius.circular(radius)), outer);
  final i = o.deflate(gap);
  canvas.drawRRect(RRect.fromRectAndRadius(i, Radius.circular(math.max(0, radius - gap))), inner);
  if (!lozenges) return;
  final fill = Paint()..color = color;
  final d = gap * 0.9;
  final inset = gap + radius * 0.45 + d;
  for (final c in [
    Offset(o.left + inset, o.top + inset),
    Offset(o.right - inset, o.top + inset),
    Offset(o.left + inset, o.bottom - inset),
    Offset(o.right - inset, o.bottom - inset),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(c.dx, c.dy - d)
        ..lineTo(c.dx + d * 0.7, c.dy)
        ..lineTo(c.dx, c.dy + d)
        ..lineTo(c.dx - d * 0.7, c.dy)
        ..close(),
      fill,
    );
  }
}

// Draws a shamsa: a lobed medallion with an eight-point star and a small centre ring, as in the openings of illuminated Qurans.
void paintShamsa(Canvas canvas, Offset center, double radius, Color color,
    {double strokeWidth = 1, bool outerRing = false}) {
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = strokeWidth
    ..strokeJoin = StrokeJoin.round;
  const lobes = 16;
  final lobed = Path();
  for (var i = 0; i <= lobes; i++) {
    final a = 2 * math.pi * i / lobes;
    final p = center + Offset(math.cos(a), math.sin(a)) * radius * 0.86;
    if (i == 0) {
      lobed.moveTo(p.dx, p.dy);
    } else {
      final mid = 2 * math.pi * (i - 0.5) / lobes;
      final ctrl = center + Offset(math.cos(mid), math.sin(mid)) * radius * 1.04;
      lobed.quadraticBezierTo(ctrl.dx, ctrl.dy, p.dx, p.dy);
    }
  }
  canvas.drawPath(lobed, paint);
  final star = Path();
  for (var i = 0; i < 16; i++) {
    final a = math.pi * i / 8 - math.pi / 2;
    final r = i.isEven ? radius * 0.66 : radius * 0.42;
    final p = center + Offset(math.cos(a), math.sin(a)) * r;
    if (i == 0) {
      star.moveTo(p.dx, p.dy);
    } else {
      star.lineTo(p.dx, p.dy);
    }
  }
  star.close();
  canvas.drawPath(star, paint);
  canvas.drawCircle(center, radius * 0.2, paint);
  if (outerRing) canvas.drawCircle(center, radius * 1.16, paint..strokeWidth = strokeWidth * 0.6);
}

// Returns the outline of a cartouche like the surah headings of a printed mushaf: a band whose two ends close in pointed lobes.
Path cartouchePath(Rect rect) {
  final h = rect.height;
  final ear = h * 0.55;
  final top = rect.top;
  final bottom = rect.bottom;
  final midY = rect.center.dy;
  final left = rect.left;
  final right = rect.right;
  return Path()
    ..moveTo(left + ear, top)
    ..lineTo(right - ear, top)
    ..cubicTo(right - ear * 0.35, top, right - ear * 0.15, midY - h * 0.28, right, midY)
    ..cubicTo(right - ear * 0.15, midY + h * 0.28, right - ear * 0.35, bottom, right - ear, bottom)
    ..lineTo(left + ear, bottom)
    ..cubicTo(left + ear * 0.35, bottom, left + ear * 0.15, midY + h * 0.28, left, midY)
    ..cubicTo(left + ear * 0.15, midY - h * 0.28, left + ear * 0.35, top, left + ear, top)
    ..close();
}

// Draws a running arabesque scroll: a gentle stem with small leaves turning alternately up and down along a band.
void paintVineBand(Canvas canvas, Rect band, Color color, {double period = 34}) {
  final stem = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.9
    ..strokeCap = StrokeCap.round;
  final leaf = Paint()..color = color;
  final amp = band.height * 0.22;
  final mid = band.center.dy;
  final path = Path()..moveTo(band.left, mid);
  for (var x = band.left; x <= band.right; x += 2) {
    path.lineTo(x, mid + amp * math.sin((x - band.left) / period * 2 * math.pi));
  }
  canvas.drawPath(path, stem);
  var up = true;
  for (var x = band.left + period / 4; x < band.right; x += period / 2) {
    final y = mid + amp * math.sin((x - band.left) / period * 2 * math.pi);
    final dir = up ? -1.0 : 1.0;
    final tip = Offset(x + period * 0.18, y + dir * band.height * 0.42);
    canvas.drawPath(
      Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x + period * 0.02, tip.dy, tip.dx, tip.dy)
        ..quadraticBezierTo(x + period * 0.2, y + dir * band.height * 0.08, x, y)
        ..close(),
      leaf,
    );
    canvas.drawCircle(Offset(x - period * 0.1, y - dir * band.height * 0.18), 1.1, leaf);
    up = !up;
  }
}

// Paints a manuscript frame around its child's area.
class IlluminatedFramePainter extends CustomPainter {
  final Color color;
  final double radius;
  final bool lozenges;

  // Creates the painter; lozenges adds the small corner ornaments.
  const IlluminatedFramePainter({required this.color, this.radius = 8, this.lozenges = true});

  // Draws the frame on the full canvas.
  @override
  void paint(Canvas canvas, Size size) =>
      paintIlluminatedFrame(canvas, Offset.zero & size, color, radius: radius, lozenges: lozenges);

  // Repaints when the look changes.
  @override
  bool shouldRepaint(covariant IlluminatedFramePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius || oldDelegate.lozenges != lozenges;
}

// Paints a horizontal arabesque band across its area.
class VineBandPainter extends CustomPainter {
  final Color color;

  // Creates the painter.
  const VineBandPainter({required this.color});

  // Draws the band on the full canvas.
  @override
  void paint(Canvas canvas, Size size) => paintVineBand(canvas, Offset.zero & size, color);

  // Repaints when the color changes.
  @override
  bool shouldRepaint(covariant VineBandPainter oldDelegate) => oldDelegate.color != color;
}
