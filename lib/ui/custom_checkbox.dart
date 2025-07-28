import 'package:flutter/material.dart';

class XCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final double size;
  final Color activeColor;
  final int? colorOverride;

  const XCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.size = 24.0,
    this.activeColor = Colors.blue,
    this.colorOverride,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color borderColor;

    if (value) {
      if (colorOverride != null) {
        backgroundColor = Color(colorOverride!);
        borderColor = backgroundColor;
      } else {
        backgroundColor = activeColor;
        borderColor = activeColor;
      }
    } else {
      backgroundColor = Colors.transparent;
      borderColor = Colors.grey;
    }

    return buildAsciiBox(context);

    // return GestureDetector(
    //   onTap: () => onChanged?.call(!value),
    //   child: AnimatedContainer(
    //     duration: const Duration(milliseconds: 200),
    //     width: size,
    //     height: size,
    //     decoration: BoxDecoration(
    //       color: backgroundColor,
    //       borderRadius: BorderRadius.circular(1.0),
    //       border: Border.all(color: borderColor, width: 1.0),
    //     ),
    //     child: null,
    //   ),
    // );
  }

  Widget buildAsciiBox(BuildContext context) {
    Color backgroundColor;
    Color borderColor;
    Color textColor;

    if (value) {
      if (colorOverride != null) {
        backgroundColor = Color(colorOverride!);
        borderColor = backgroundColor;
        final brightness =
            ThemeData.estimateBrightnessForColor(backgroundColor);
        textColor = brightness == Brightness.dark ? Colors.white : Colors.black;
      } else {
        backgroundColor = activeColor;
        borderColor = activeColor;
        textColor = Colors.white;
      }
    } else {
      backgroundColor = Colors.transparent;
      borderColor = Colors.grey.withOpacity(0.2);
      textColor = Colors.transparent;
    }

    return GestureDetector(
      onTap: () => onChanged?.call(!value),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: backgroundColor,
          border: Border.all(color: borderColor, width: 0.2),
        ),
        child: value
            ? Center(
                child: Text(
                  '■',
                  style: TextStyle(color: textColor, fontSize: size * 0.7),
                ),
              )
            : null,
      ),
    );
  }
}

// Alternative characters: '█', '▓', '▒', '░', '●', '◆', 'X'
