import 'package:flutter/material.dart';

class XCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final double size;
  final Color activeColor;

  const XCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.size = 24.0,
    this.activeColor = Colors.blue,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged?.call(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: value ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(2.0),
          border: Border.all(
            color: value ? activeColor : Colors.grey,
            width: 0.5,
          ),
        ),
        child: value
            ? Icon(Icons.check, size: size / 2, color: Colors.white)
            : null,
      ),
    );
  }
}
