import 'dart:async';
import 'dart:typed_data';

import 'package:check_box_saga/file_picker.dart';
import 'package:check_box_saga/image_processor.dart';
import 'package:check_box_saga/ui/custom_checkbox.dart';
import 'package:flutter/material.dart';
import 'package:get_thumbnail_video/index.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';

import 'custom_check_box_two.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool loading = true;
  final _size = 14.0; // Size of each checkbox
  List<List<int>> _brightnessMatrix = []; // Current matrix to display
  List<List<List<int>>> _allMatrices = []; // Store all matrices
  int _currentFrameIndex = 0;
  Timer? _timer;

  late final int gridColumn;
  late final int gridRow;
  void _initSize() {
    final mq = MediaQuery.of(context);
    final availableH = mq.size.height - mq.padding.vertical - kToolbarHeight;
    final availableW = mq.size.width - mq.padding.horizontal;
    final isTablet = mq.size.shortestSide > 600;
    final isLandscape = mq.orientation == Orientation.landscape;

    double wFactor, hFactor;

    if (isTablet && isLandscape) {
      wFactor = 0.95;
      hFactor = (availableW / availableH > 1.5) ? 0.5 : 0.95;
    } else if (isTablet) {
      wFactor = hFactor = 0.95;
    } else if (isLandscape) {
      wFactor = 0.95;
      hFactor = 0.95;
    } else {
      wFactor = hFactor = 1.0;
    }

    gridRow =
        ((availableW * wFactor) ~/ _size).clamp(10, double.infinity).toInt();
    gridColumn =
        ((availableH * hFactor) ~/ _size).clamp(10, double.infinity).toInt();

    loading = false;
    _brightnessMatrix = List.generate(gridColumn, (_) {
      return List.generate(gridRow, (i) => i % 2 == 0 ? 255 : 0);
    });

    setState(() {});
  }

  Future<List<Uint8List>> _extractFrames(String video, int numFrames) async {
    List<Uint8List> frameFiles = [];

    try {
      for (int i = 0; i < numFrames; i++) {
        int timeMs = (i * 1000 / 30).round();

        final start = DateTime.now();
        final thumbnailData = await VideoThumbnail.thumbnailData(
          video: video,
          imageFormat: ImageFormat.PNG,
          maxWidth: (gridRow * 0.85).toInt(),
          maxHeight: (gridColumn * 0.85).toInt(),
          timeMs: timeMs,
          quality: 30,
        );

        frameFiles.add(thumbnailData);
        final extractTime = DateTime.now().difference(start).inMilliseconds;
        debugPrint(
            'Extracted frame ${i + 1} in ${extractTime}ms | time ${timeMs}ms');
      }

      debugPrint('Extracted ${frameFiles.length} frames');
    } catch (e) {
      debugPrint('Error extracting video frames: $e');
    }
    return frameFiles;
  }

  // Future<void> _processFrameList(List<Uint8List> frameFiles) async {
  //   debugPrint("Starting to process ${frameFiles.length} frames");
  //
  //   try {
  //     for (int i = 0; i < frameFiles.length; i++) {
  //       final start = DateTime.now();
  //       await _processImageByte(frameFiles[i]);
  //       final processTime = DateTime.now().difference(start).inMilliseconds;
  //       debugPrint('Frame ${i + 1} processing time: $processTime ms');
  //       await Future.delayed(const Duration(milliseconds: 1));
  //     }
  //     debugPrint('All frames processed');
  //   } catch (e) {
  //     debugPrint('Error processing frame list: $e');
  //   } finally {}
  // }

  Future<List<List<List<int>>>> _processAllFrames(
    List<Uint8List> frames,
  ) async {
    List<List<List<int>>> matrices = [];
    for (var frame in frames) {
      final matrix = await ImageProcessor().getBrightnessMatrixByte(
        frame,
        maxWidth: (gridRow * 0.85).toInt(),
        maxHeight: (gridColumn * 0.85).toInt(),
      );
      matrices.add(matrix);
    }
    return matrices;
  }

  void _startAnimation(List<List<List<int>>> matrices) {
    _currentFrameIndex = 0;
    _timer?.cancel();

    _timer = Timer.periodic(Duration(milliseconds: 30), (timer) {
      // 30fps
      if (_currentFrameIndex < matrices.length) {
        setState(() {
          _brightnessMatrix = matrices[_currentFrameIndex];
        });
        _currentFrameIndex++;
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _onTap() async {
    debugPrint("Got Tapped");
    final result = await FilePicker().pickVideo();
    debugPrint("Called await FilePicker().pickImage");
    if (result == null) return;

    final int totalFrames = 200 * 2;
    final frameFiles = await _extractFrames(result.path, totalFrames);
    final matrices = await _processAllFrames(frameFiles);
    _allMatrices = matrices;
    _startAnimation(matrices);
    // final frameFiles = await _extractFrames(result.path, _totalFrames);
    // await _processFrameList(frameFiles);
  }

  // Future<void> _processImageByte(Uint8List image) async {
  //   final matrixList = await ImageProcessor().getBrightnessMatrixByte(
  //     image,
  //     maxWidth: (gridW * 0.85).toInt(),
  //     maxHeight: (gridH * 0.85).toInt(),
  //   );
  //   _brightnessMatrix = matrixList;
  //   setState(() {});
  // }

  @override
  void didUpdateWidget(covariant HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // debugPrint("didUpdateWidget");
    // _processFrameList(_frameFiles);
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initSize();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenW = mediaQuery.size.width;
    final screenH = mediaQuery.size.height;

    final Widget body = Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onTap: _onTap,
          child: Text(
            'Checkbox Saga:  ${screenW.toStringAsFixed(2)} X ${screenH.toStringAsFixed(2)} ${loading ? '' : '($gridColumn by $gridRow = ${gridColumn * gridRow})'}',
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ),
        elevation: 1,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 0),
        child: loading
            ? Center(child: CircularProgressIndicator())
            : Center(
                child: CustomPaint(
                  size: Size(gridRow * _size, gridColumn * _size),
                  painter: CheckboxGridPainter(
                    brightnessMatrix: _brightnessMatrix,
                    cellSize: _size,
                    row: gridRow,
                    column: gridColumn,
                  ),
                ),
              ),
        // : Column(
        //     mainAxisAlignment: MainAxisAlignment.center,
        //     children: List.generate(gridColumn, (column) {
        //       return _row(column, gridRow);
        //     }),
        //   ),
      ),
    );
    return body;
  }

  Widget _row(int column, int row) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(row, (i) {
        bool value = false;
        int? brightness;
        if (column < _brightnessMatrix.length &&
            i < _brightnessMatrix[column].length) {
          value = _brightnessMatrix[column][i] != 255;
          brightness = _brightnessMatrix[column][i];
        }

        return XCheckbox(value: value, size: _size, colorOverride: brightness);
      }),
    );
  }
}
