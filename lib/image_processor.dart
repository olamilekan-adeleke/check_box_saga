import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

final class ImageProcessor {
  const ImageProcessor();

  Future<List<List<double>>> getBrightnessMatrix(File imageFile) async {
    Uint8List bytes = imageFile.readAsBytesSync().buffer.asUint8List();

    img.Image? image = img.decodeImage(bytes);
    if (image == null) throw Exception('Failed to decode image');

    int width = image.width;
    int height = image.height;

    if (kDebugMode) {
      print('Image dimensions: ${width}x$height');
      print('Pixel data length: ${bytes.length}');
      print('Expected length: ${width * height * 4}');
    }

    List<List<double>> brightnessMatrix = List.generate(
      height,
      (row) => List.generate(width, (col) => 0.0),
    );

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final int pixelIndex = (y * width + x) * 4; // 4 bytes for (RGBA)

        if (pixelIndex + 3 < bytes.length) {
          final int r = bytes[pixelIndex];
          final int g = bytes[pixelIndex + 1];
          final int b = bytes[pixelIndex + 2];
          // Alpha at bytes[pixelIndex + 3] if needed

          // Calculate brightness using luminance formula
          final double brightness =
              (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255.0;
          brightnessMatrix[y][x] = brightness;
        } else {
          print('Warning: Pixel index $pixelIndex out of bounds');
          brightnessMatrix[y][x] = 0.0; // Default to black
        }
      }
    }

    return brightnessMatrix;
  }
}
