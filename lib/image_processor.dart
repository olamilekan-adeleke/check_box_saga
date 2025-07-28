import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

final class ImageProcessor {
  const ImageProcessor();

  Future<List<List<int>>> getBrightnessMatrixByte(
    Uint8List imageByte, {
    required int maxWidth,
    required int maxHeight,
  }) async {
    Uint8List bytes = imageByte;
    img.Image? image = img.decodeImage(bytes);

    if (image == null) throw Exception('Failed to decode image');

    double aspectRatio = image.width / image.height;
    int targetWidth, targetHeight;

    if (aspectRatio > 1) {
      // Landscape: fit to width
      targetWidth = maxWidth;
      targetHeight = (maxWidth / aspectRatio).round();
      if (targetHeight > maxHeight) {
        targetHeight = maxHeight;
        targetWidth = (maxHeight * aspectRatio).round();
      }
    } else {
      // Portrait: fit to height
      targetHeight = maxHeight;
      targetWidth = (maxHeight * aspectRatio).round();
      if (targetWidth > maxWidth) {
        targetWidth = maxWidth;
        targetHeight = (maxWidth / aspectRatio).round();
      }
    }

    image = img.copyResize(image, width: targetWidth, height: targetHeight);

    int width = image.width;
    int height = image.height;

    if (kDebugMode) {
      // print('Original: ${image.width}x${image.height}');
      // print('Max grid: ${maxWidth}x$maxHeight');
      // print('Target: ${targetWidth}x$targetHeight');
      // print('Aspect ratio: $aspectRatio');
      //
      // print('Image dimensions: ${width}x$height');
      // print('Image format: ${image.format}');
      // print('Bytes per pixel: ${image.format}');
      // print('Total pixels: ${width * height}');
    }

    List<List<int>> brightnessMatrix = List.generate(
      height,
      (row) => List.generate(width, (col) => 0),
    );

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        img.Pixel pixel = image.getPixel(x, y);
        final int r = pixel.r.toInt();
        final int g = pixel.g.toInt();
        final int b = pixel.b.toInt();

        int hexValue = (r << 16) | (g << 8) | b;
        brightnessMatrix[y][x] = hexValue;
      }
    }

    return brightnessMatrix;
  }

  Future<List<List<int>>> getBrightnessMatrix(
    File imageFile, {
    required int maxWidth,
    required int maxHeight,
  }) async {
    Uint8List bytes = imageFile.readAsBytesSync().buffer.asUint8List();
    img.Image? image = img.decodeImage(bytes);

    if (image == null) throw Exception('Failed to decode image');

    double aspectRatio = image.width / image.height;
    int targetWidth, targetHeight;

    if (aspectRatio > 1) {
      // Landscape: fit to width
      targetWidth = maxWidth;
      targetHeight = (maxWidth / aspectRatio).round();
      if (targetHeight > maxHeight) {
        targetHeight = maxHeight;
        targetWidth = (maxHeight * aspectRatio).round();
      }
    } else {
      // Portrait: fit to height
      targetHeight = maxHeight;
      targetWidth = (maxHeight * aspectRatio).round();
      if (targetWidth > maxWidth) {
        targetWidth = maxWidth;
        targetHeight = (maxWidth / aspectRatio).round();
      }
    }

    image = img.copyResize(image, width: targetWidth, height: targetHeight);

    int width = image.width;
    int height = image.height;

    if (kDebugMode) {
      print('Original: ${image.width}x${image.height}');
      print('Max grid: ${maxWidth}x$maxHeight');
      print('Target: ${targetWidth}x$targetHeight');
      print('Aspect ratio: $aspectRatio');

      print('Image dimensions: ${width}x$height');
      print('Image format: ${image.format}');
      print('Bytes per pixel: ${image.format}');
      print('Total pixels: ${width * height}');
    }

    List<List<int>> brightnessMatrix = List.generate(
      height,
      (row) => List.generate(width, (col) => 0),
    );

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        img.Pixel pixel = image.getPixel(x, y);
        final int r = pixel.r.toInt();
        final int g = pixel.g.toInt();
        final int b = pixel.b.toInt();

        int hexValue = (r << 16) | (g << 8) | b;
        brightnessMatrix[y][x] = hexValue;
      }
    }

    if (kDebugMode) {
      print('Brightness matrix created successfully');
      print(
          'Matrix dimensions: ${brightnessMatrix.length}x${brightnessMatrix[0].length}');
    }

    return brightnessMatrix;
  }
}
