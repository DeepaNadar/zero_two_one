import 'dart:math' as math;

import 'package:flutter/material.dart';

enum AppGlyph {
  watchlist,
  market,
  portfolio,
  orders,
  profile,
  sliders,
  search,
  edit,
}

/// The prototype's rounded 24-unit outline icons.
class AppIcon extends StatelessWidget {
  const AppIcon(this.glyph, {super.key, this.size, this.color});

  final AppGlyph glyph;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return SizedBox.square(
      dimension: size ?? theme.size ?? 20,
      child: CustomPaint(
        painter: _GlyphPainter(glyph, color ?? theme.color ?? Colors.black),
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.glyph, this.color);

  final AppGlyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.75
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    void lines(List<Offset> points, {bool close = false}) =>
        canvas.drawPath(Path()..addPolygon(points, close), paint);

    switch (glyph) {
      case AppGlyph.watchlist:
        lines(const [
          Offset(12, 3),
          Offset(14.8, 8.7),
          Offset(21, 9.6),
          Offset(16.5, 14),
          Offset(17.5, 20.2),
          Offset(12, 17.2),
          Offset(6.5, 20.2),
          Offset(7.5, 14),
          Offset(3, 9.6),
          Offset(9.2, 8.7),
        ], close: true);
      case AppGlyph.market:
        lines(const [Offset(3, 3), Offset(3, 21), Offset(21, 21)]);
        lines(const [
          Offset(7, 15),
          Offset(11, 11),
          Offset(14, 14),
          Offset(19, 8),
        ]);
      case AppGlyph.portfolio:
        canvas.drawPath(
          Path()
            ..moveTo(21, 12)
            ..arcTo(const Rect.fromLTWH(3, 3, 18, 18), 0, math.pi * 1.5, false)
            ..lineTo(12, 12)
            ..close(),
          paint,
        );
        canvas.drawPath(
          Path()
            ..moveTo(15, 3.5)
            ..quadraticBezierTo(19, 4.5, 20.5, 9)
            ..lineTo(15, 9)
            ..close(),
          paint,
        );
      case AppGlyph.orders:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(5, 3, 14, 18),
            const Radius.circular(2),
          ),
          paint,
        );
        canvas.drawLine(const Offset(9, 8), const Offset(15, 8), paint);
        canvas.drawLine(const Offset(9, 12), const Offset(15, 12), paint);
        canvas.drawLine(const Offset(9, 16), const Offset(13, 16), paint);
      case AppGlyph.profile:
        canvas.drawCircle(const Offset(12, 8), 4, paint);
        canvas.drawArc(
          const Rect.fromLTWH(4, 13, 16, 16),
          math.pi,
          math.pi,
          false,
          paint,
        );
      case AppGlyph.sliders:
        for (final (y, x) in [(6.0, 15.0), (12.0, 9.0), (18.0, 17.0)]) {
          canvas.drawLine(Offset(4, y), Offset(x - 3, y), paint);
          canvas.drawCircle(Offset(x, y), 2, paint);
          canvas.drawLine(Offset(x + 3, y), Offset(20, y), paint);
        }
      case AppGlyph.search:
        canvas.drawCircle(const Offset(11, 11), 7, paint);
        canvas.drawLine(const Offset(16.7, 16.7), const Offset(21, 21), paint);
      case AppGlyph.edit:
        canvas.drawPath(
          Path()
            ..moveTo(16.5, 3.5)
            ..quadraticBezierTo(18, 2, 19.5, 3.5)
            ..quadraticBezierTo(21, 5, 19.5, 6.5)
            ..lineTo(7, 19)
            ..lineTo(3, 20)
            ..lineTo(4, 16)
            ..close(),
          paint,
        );
        canvas.drawLine(const Offset(12, 20), const Offset(21, 20), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      glyph != oldDelegate.glyph || color != oldDelegate.color;
}
