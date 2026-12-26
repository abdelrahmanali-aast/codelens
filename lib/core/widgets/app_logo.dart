import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The CodeLens logo: a magnifying lens with code brackets inside.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _LogoPainter(Theme.of(context).colorScheme.onSurface),
    );
  }
}

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.bracketColor);

  final Color bracketColor;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final lens = stroke(AppTheme.accent, s * 0.08);
    canvas.drawCircle(Offset(s * 0.44, s * 0.44), s * 0.34, lens);
    canvas.drawLine(
      Offset(s * 0.70, s * 0.70),
      Offset(s * 0.90, s * 0.90),
      stroke(AppTheme.accent, s * 0.11),
    );

    final code = stroke(bracketColor, s * 0.055);
    canvas.drawPath(
      Path()
        ..moveTo(s * 0.35, s * 0.34)
        ..lineTo(s * 0.25, s * 0.44)
        ..lineTo(s * 0.35, s * 0.54)
        ..moveTo(s * 0.53, s * 0.34)
        ..lineTo(s * 0.63, s * 0.44)
        ..lineTo(s * 0.53, s * 0.54),
      code,
    );
    canvas.drawLine(
      Offset(s * 0.48, s * 0.31),
      Offset(s * 0.40, s * 0.57),
      code,
    );
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.bracketColor != bracketColor;
}
