import 'package:check_box_saga/image_processor.dart';
import 'package:flutter/material.dart';

class CheckboxGridPainter extends CustomPainter {
  final BrightnessMatrix brightnessMatrix;
  final double cellSize;
  final int row;
  final int column;

  CheckboxGridPainter({
    required this.brightnessMatrix,
    required this.cellSize,
    required this.row,
    required this.column,
  });

  static final _strokePaint = Paint()
    ..color = Colors.grey
    ..strokeWidth = 0.5
    ..style = PaintingStyle.stroke;

  static final _fillPaint = Paint()..style = PaintingStyle.fill;

  static final _checkPaint = Paint()
    ..color = Colors.white
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    if (brightnessMatrix.isEmpty) return;

    final testCol = brightnessMatrix.length; // ~/ 2.6;
    final testRow = brightnessMatrix.first.length; // ~/ 2;
    final cellColSize = testCol * cellSize;
    final cellRowSize = testRow * cellSize;

    final offsetX = (size.width - cellRowSize) / 2;
    final offsetY = (size.height - cellColSize) / 2;
    final deflateSize = (cellSize / 2) * 0.2;
    final cornerRadius = cellSize < 20 ? 2.0 : 4.0;
    final innerCornerRadius = 4.0;

    final List<RRect> strokeRects = [];
    final List<RRect> blueRects = [];
    final List<Path> checkPaths = [];

    for (int column = 0; column < testCol; column++) {
      for (int row = 0; row < testRow; row++) {
        final x = offsetX + (row * cellSize);
        final y = offsetY + (column * cellSize);

        final rect = Rect.fromLTWH(x, y, cellSize, cellSize);
        final innerRect = rect.deflate(deflateSize);

        strokeRects.add(
          RRect.fromRectAndRadius(rect, Radius.circular(cornerRadius)),
        );

        bool check = false;
        bool shouldBeBlue = false;

        if (column < brightnessMatrix.length &&
            row < brightnessMatrix[column].length) {
          final matrixValue = brightnessMatrix[column][row];
          check = ![16777215, 255].contains(matrixValue);

          final backgroundColor = Color(matrixValue);
          final b = ThemeData.estimateBrightnessForColor(backgroundColor);
          shouldBeBlue = b == Brightness.dark;
        }

        if (shouldBeBlue) {
          blueRects.add(RRect.fromRectAndRadius(
            innerRect,
            Radius.circular(innerCornerRadius),
          ));
        }

        if (check) {
          final center = innerRect.center;
          final checkSize = innerRect.width * 0.4;

          final checkPath = Path()
            ..moveTo(center.dx - checkSize * 0.3, center.dy)
            ..lineTo(center.dx - checkSize * 0.1, center.dy + checkSize * 0.2)
            ..lineTo(center.dx + checkSize * 0.3, center.dy - checkSize * 0.2);

          checkPaths.add(checkPath);
        }
      }
    }

    for (final strokeRect in strokeRects) {
      canvas.drawRRect(strokeRect, _strokePaint);
    }

    if (blueRects.isNotEmpty) {
      _fillPaint.color = Colors.blue;
      for (final blueRect in blueRects) {
        canvas.drawRRect(blueRect, _fillPaint);
      }
    }

    for (final checkPath in checkPaths) {
      canvas.drawPath(checkPath, _checkPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CheckboxGridPainter oldDelegate) {
    return brightnessMatrix != oldDelegate.brightnessMatrix ||
        cellSize != oldDelegate.cellSize ||
        row != oldDelegate.row ||
        column != oldDelegate.column;
  }
}
