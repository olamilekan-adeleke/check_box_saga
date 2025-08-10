import 'package:check_box_saga/image_processor.dart';
import 'package:flutter/material.dart';

class AsciiGridPainter extends CustomPainter {
  final BrightnessMatrix brightnessMatrix;
  final double cellSize;

  AsciiGridPainter({
    required this.brightnessMatrix,
    required this.cellSize,
  });

  static const String asciiCharsBasic =
      //     "`^\",:;Il!i~+_-?][}{1)(|\\/tfjrxnuvczXYUJCLQ0OZmwqpdbkhao*#MW&8%B@\$";
      //     "█▓▒░┍┑┕┙━┃┎┒┖┚│┌┐└┘╭╮╰╯╱╲╳●○◯◔◕◐◑◒◓◍◎◉✺✹✸✷✶✵✴✳✲✱✰✯✭✬✫✪✩✧✦✥✤✣✢✡      ";
      "░▒▓█■□▢▣▤▥▦▧▨▩▪▫▬▭▮▯▰▱▲△▴▵▶▷▸▹►▻▼▽▾▿◀◁";

  static Color textColor = Colors.black;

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

        if (column < brightnessMatrix.length &&
            row < brightnessMatrix[column].length) {
          final colorValue = brightnessMatrix[column][row];
          final color = Color(colorValue).withAlpha(255);

          final brightness = _calculateBrightness(color);

          final charIndex = (brightness * (asciiCharsBasic.length - 1)).round();
          final asciiChar =
              asciiCharsBasic[charIndex.clamp(0, asciiCharsBasic.length - 1)];

          final textPainter = _getTextPainter(asciiChar);

          final textX = x + (cellSize - textPainter.width) / 2;
          final textY = y + (cellSize - textPainter.height) / 2;
          textPainter.paint(canvas, Offset(textX, textY));
        }
      }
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
    // i have no idea why this is this fucking low
    const minB = 0.0;
    const maxB = 0.005;

    final normalized = (brightness - minB) / (maxB - minB);
    return normalized.clamp(0.0, 1.0);
  }

  final Map<String, TextPainter> _textCache = {};
  TextPainter _getTextPainter(String text) {
    final fontSize = cellSize * 0.8;
    final key = '${text}_${fontSize}_${textColor.value}';

    if (!_textCache.containsKey(key)) {
      _textCache[key] = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: fontSize,
            color: textColor,
            fontFamily: 'monospace',
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
    }

    return _textCache[key]!;
  }

  @override
  bool shouldRepaint(covariant AsciiGridPainter oldDelegate) {
    return brightnessMatrix != oldDelegate.brightnessMatrix ||
        cellSize != oldDelegate.cellSize;
  }
}
