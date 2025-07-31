import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:get_thumbnail_video/index.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:image/image.dart' as img;

typedef BrightnessMatrix = List<List<int>>;
typedef Frames = List<Uint8List>;

final class ImageProcessor {
  const ImageProcessor();

  static Future<BrightnessMatrix> getBrightnessMatrixByte(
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

    BrightnessMatrix brightnessMatrix = List.generate(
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

  static Future<Frames> extractFrames(
    String video,
    int numFrames,
    Size size,
    ValueChanged<int> frameCounts,
  ) async {
    final Frames frameFiles = [];

    try {
      for (int i = 0; i < numFrames; i++) {
        int timeMs = (i * 1000 / 30).round();

        final start = DateTime.now();
        final thumbnailData = await VideoThumbnail.thumbnailData(
          video: video,
          imageFormat: ImageFormat.PNG,
          maxWidth: size.width.toInt(),
          maxHeight: size.height.toInt(),
          timeMs: timeMs,
          quality: 30,
        );

        frameFiles.add(thumbnailData);
        final extractTime = DateTime.now().difference(start).inMilliseconds;
        frameCounts.call(1);
        debugPrint(
          'Extracted frame ${i + 1} in ${extractTime}ms | time ${timeMs}ms',
        );
      }
    } catch (e) {
      debugPrint('Error extracting video frames: $e');
    }
    return frameFiles;
  }

  static Future<List<BrightnessMatrix>> processFrames(
    Frames frames,
    Size size,
  ) async {
    List<BrightnessMatrix> matrices = [];
    for (var frame in frames) {
      final matrix = await getBrightnessMatrixByte(
        frame,
        maxWidth: size.width.toInt(),
        maxHeight: size.height.toInt(),
      );
      matrices.add(matrix);
    }

    return matrices;
  }
}
