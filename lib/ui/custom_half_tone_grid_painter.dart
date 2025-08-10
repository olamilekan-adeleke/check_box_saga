import 'package:check_box_saga/image_processor.dart';
import 'package:flutter/material.dart';

enum HalftoneStyle { circular, square }

class HalftoneGridPainter extends CustomPainter {
  final BrightnessMatrix brightnessMatrix;
  final double cellSize;
  final HalftoneStyle style;

  HalftoneGridPainter({
    required this.brightnessMatrix,
    required this.cellSize,
    this.style = HalftoneStyle.circular,
  });

  static Color dotColor = Colors.black;
  static double minDotSize = 0.1;
  static double maxDotSize = 0.9;

  @override
  void paint(Canvas canvas, Size size) {
    if (brightnessMatrix.isEmpty) return;

    final testCol = brightnessMatrix.length;
    final testRow = brightnessMatrix.first.length;
    final cellColSize = testCol * cellSize;
    final cellRowSize = testRow * cellSize;

    final offsetX = (size.width - cellRowSize) / 2;
    final offsetY = (size.height - cellColSize) / 2;

    final dotPaint = Paint()
      ..color = dotColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    for (int column = 0; column < testCol; column++) {
      for (int row = 0; row < testRow; row++) {
        final x = offsetX + (row * cellSize);
        final y = offsetY + (column * cellSize);

        if (column < brightnessMatrix.length &&
            row < brightnessMatrix[column].length) {
          final colorValue = brightnessMatrix[column][row];
          final color = Color(colorValue).withAlpha(255);

          final brightness = _calculateBrightness(color);

          final dotSizeRatio =
              minDotSize + (brightness * (maxDotSize - minDotSize));
          _drawHalftoneDot(canvas, x, y, cellSize, dotSizeRatio, dotPaint);
        }
      }
    }
  }

  void _drawHalftoneDot(
    Canvas canvas,
    double x,
    double y,
    double cellSize,
    double sizeRatio,
    Paint paint,
  ) {
    final centerX = x + cellSize / 2;
    final centerY = y + cellSize / 2;
    final maxRadius = cellSize / 2;

    switch (style) {
      case HalftoneStyle.circular:
        final radius = maxRadius * sizeRatio;
        canvas.drawCircle(Offset(centerX, centerY), radius, paint);
        break;

      case HalftoneStyle.square:
        final size = cellSize * sizeRatio;
        final rect = Rect.fromCenter(
          center: Offset(centerX, centerY),
          width: size,
          height: size,
        );
        canvas.drawRect(rect, paint);
        break;
    }
  }

  final Map<Color, double> _brightnessCache = {};
  double _calculateBrightness(Color color) {
    if (!_brightnessCache.containsKey(color)) {
      final val = (0.299 * color.r + 0.587 * color.g + 0.114 * color.b) / 255.0;
      final actual = _normalize(val);
      _brightnessCache[color] = actual;
    }

    return _brightnessCache[color]!;
  }

  double _normalize(double brightness) {
    const minB = 0.0;
    const maxB = 0.005;

    final normalized = (brightness - minB) / (maxB - minB);
    return normalized.clamp(0.0, 1.0);
  }

  @override
  bool shouldRepaint(covariant HalftoneGridPainter oldDelegate) {
    return brightnessMatrix != oldDelegate.brightnessMatrix ||
        cellSize != oldDelegate.cellSize ||
        style != oldDelegate.style;
  }
}
