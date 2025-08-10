import 'package:check_box_saga/image_processor.dart';
import 'package:flutter/material.dart';

class ColorGridPainter extends CustomPainter {
  final BrightnessMatrix brightnessMatrix;
  final double cellSize;

  const ColorGridPainter({
    required this.brightnessMatrix,
    required this.cellSize,
  });

  static final _fillPaint = Paint()..style = PaintingStyle.fill;

  @override
  void paint(Canvas canvas, Size size) {
    if (brightnessMatrix.isEmpty) return;

    final testCol = brightnessMatrix.length;
    final testRow = brightnessMatrix.first.length;
    final cellColSize = testCol * cellSize;
    final cellRowSize = testRow * cellSize;

    final offsetX = (size.width - cellRowSize) / 2;
    final offsetY = (size.height - cellColSize) / 2;

    for (int column = 0; column < testCol; column++) {
      for (int row = 0; row < testRow; row++) {
        final x = offsetX + (row * cellSize);
        final y = offsetY + (column * cellSize);

        final rect = Rect.fromLTWH(x, y, cellSize, cellSize);

        if (column < brightnessMatrix.length &&
            row < brightnessMatrix[column].length) {
          final colorValue = brightnessMatrix[column][row];
          final actualColor = Color(colorValue).withAlpha(255);

          // TODO: investigate grouping draw command by colors to save GPU cycle and context switching
          _fillPaint.color = actualColor;
          canvas.drawRect(rect, _fillPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant ColorGridPainter oldDelegate) {
    return brightnessMatrix != oldDelegate.brightnessMatrix ||
        cellSize != oldDelegate.cellSize;
  }
}
