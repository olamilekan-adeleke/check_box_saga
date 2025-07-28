import 'package:flutter/material.dart';

class CheckboxGridPainter extends CustomPainter {
  final List<List<int>> brightnessMatrix;
  final double cellSize;
  final int row;
  final int column;

  CheckboxGridPainter({
    required this.brightnessMatrix,
    required this.cellSize,
    required this.row,
    required this.column,
  });

  @override
  void paint(Canvas canvas, Size size) {
    debugPrint('brightnessMatrix.isEmpty: ${brightnessMatrix.isEmpty}');
    if (brightnessMatrix.isEmpty) return;

    // final paint_ = Paint()
    //   ..color = Colors.blue.withValues(alpha: 0.2)
    //   ..style = PaintingStyle.fill;
    //
    // final box = Offset.zero & size;
    // canvas.drawRect(box, paint_);

    final paint = Paint()
      ..color = Colors.grey
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    final testCol = brightnessMatrix.length; // ~/ 2.6;
    final testRow = brightnessMatrix.first.length; // ~/ 2;

    final cellColSize = testCol * cellSize;
    final cellRowSize = testRow * cellSize;

    for (int column = 0; column < testCol; column++) {
      for (int row = 0; row < testRow; row++) {
        final rect = Rect.fromLTWH(
          // (size.width - cellRowSize) / 2 + (i * cellSize),
          // (size.height - cellColSize) / 2 + (t * cellSize),
          0 + (row * cellSize),
          0 + (column * cellSize),
          cellSize,
          cellSize,
        );

        final innerRect = rect.deflate((cellSize / 2) * 0.3);

        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(4)),
          paint,
        );

        bool check = false;
        if (column < brightnessMatrix.length &&
            row < brightnessMatrix[column].length) {
          check = brightnessMatrix[column][row] != 255;
          // debugPrint(brightnessMatrix[column][row].toString());
        }

        final paint_ = Paint()
          ..color = !check ? Colors.blue : Colors.transparent
          // ..color = Colors.transparent
          ..style = PaintingStyle.fill;

        canvas.drawRRect(
          RRect.fromRectAndRadius(innerRect, Radius.circular(4)),
          paint_,
        );
      }
    }
  }

  // void

  @override
  bool shouldRepaint(covariant CheckboxGridPainter oldDelegate) {
    return true;
  }
}
