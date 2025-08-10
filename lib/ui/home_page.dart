import 'dart:async';

import 'package:check_box_saga/file_picker.dart';
import 'package:check_box_saga/image_processor.dart';
import 'package:check_box_saga/ui/custom_checkbox.dart';
import 'package:flutter/material.dart';

import 'custom_ascii_grid_painter.dart';
import 'custom_check_box_two.dart';
import 'custom_half_tone_grid_painter.dart';
import 'custon_color_grid_paint.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  ValueNotifier<int> frameCounts = ValueNotifier(0);
  BrightnessMatrix _brightnessMatrix = [];
  List<BrightnessMatrix> _allMatrices = [];

  bool loading = true;
  final _size = 8.0;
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

    double factor = 1;

    if (isTablet && isLandscape) {
      wFactor = factor;
      hFactor = (availableW / availableH > 1.5) ? 0.5 : factor;
    } else if (isTablet) {
      wFactor = hFactor = factor;
    } else if (isLandscape) {
      wFactor = factor;
      hFactor = factor;
    } else {
      wFactor = hFactor = 1.0;
    }

    gridRow =
        ((availableW * wFactor) ~/ _size).clamp(10, double.infinity).toInt();
    gridColumn =
        ((availableH * hFactor) ~/ _size).clamp(10, double.infinity).toInt();

    loading = false;
    setState(() {});
  }

  void _startAnimation() {
    _currentFrameIndex = 0;
    _timer?.cancel();

    _timer = Timer.periodic(Duration(milliseconds: 30), (timer) {
      if (_currentFrameIndex < _allMatrices.length) {
        setState(() => _brightnessMatrix = _allMatrices[_currentFrameIndex]);
        _currentFrameIndex++;
      } else {
        timer.cancel();
      }
    });
  }

  final int totalFrames = 200 * 3;
  Future<void> _onTap() async {
    debugPrint("Got Tapped");
    final result = await FilePicker().pickVideo();
    debugPrint("Called await FilePicker().pickImage");
    if (result == null) return;

    frameCounts.value = 0;
    _allMatrices.clear();
    _brightnessMatrix.clear();

    setState(() => loading = true);
    final frameFiles = await ImageProcessor.extractFrames(
      result.path,
      totalFrames,
      Size(gridRow.toDouble(), gridColumn.toDouble()),
      (val) => frameCounts.value += val,
    );

    setState(() => loading = false);

    final matrices = await ImageProcessor.processFrames(
      frameFiles,
      Size(gridRow.toDouble(), gridColumn.toDouble()),
    );
    _allMatrices = matrices;
    _startAnimation();
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initSize();
    });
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
            ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                ValueListenableBuilder(
                  valueListenable: frameCounts,
                  builder: (_, value, __) => Text(
                    'Processed $value / $totalFrames',
                  ),
                ),
                Center(child: CircularProgressIndicator()),
              ])
            : Center(
                child: CustomPaint(
                  size: Size(gridRow * _size, gridColumn * _size),
                  painter: ColorGridPainter(
                    // painter: AsciiGridPainter(
                    // painter: CheckboxGridPainter(
                    // painter: HalftoneGridPainter(
                    brightnessMatrix: _brightnessMatrix,
                    cellSize: _size,
                    // row: gridRow,
                    // column: gridColumn,
                  ),
                ),
              ),
        // : Center(
        //     child: CustomPaint(
        //       size: Size(gridRow * _size, gridColumn * _size),
        //       painter: CheckboxGridPainter(
        //         brightnessMatrix: _brightnessMatrix,
        //         cellSize: _size,
        //         row: gridRow,
        //         column: gridColumn,
        //       ),
        //     ),
        //   ),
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
