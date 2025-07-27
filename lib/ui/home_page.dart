import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:check_box_saga/file_picker.dart';
import 'package:check_box_saga/image_processor.dart';
import 'package:check_box_saga/ui/custom_checkbox.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Timer? _timer;
  final _size = 10.0;

  Future<void> _onTap() async {
    debugPrint("Got Tapped");
    final img = await FilePicker().pickImage();
    debugPrint("Called await FilePicker().pickImage");
    if (img == null) return;

    final imagAsFIle = File(img.path);
    final matrixList = await ImageProcessor().getBrightnessMatrix(imagAsFIle);
    debugPrint(matrixList.toString());
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // _timer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      //   setState(() {});
      // });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenW = mediaQuery.size.width;
    final screenH = mediaQuery.size.height;

    final availableH = screenH - mediaQuery.padding.vertical - kToolbarHeight;
    final availableW = screenW - mediaQuery.padding.horizontal;

    final int gridH = availableH ~/ _size;
    final int gridW = availableW ~/ _size;

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onTap: _onTap,
          child: Text(
            'Checkbox Saga:  ${screenW.toStringAsFixed(2)} X ${screenH.toStringAsFixed(2)}'
            ' ($gridH by $gridW = ${gridH * gridW})',
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ),
        elevation: 1,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(gridH, (_) => _row(gridW)),
        ),
      ),
    );
  }

  Widget _row(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final random = Random().nextInt(count);
        return XCheckbox(value: i == random, size: _size);
      }),
    );
  }
}
