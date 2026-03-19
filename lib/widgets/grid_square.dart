import 'package:flutter/material.dart';

class GridSquare extends StatelessWidget {
  final String text;
  final bool isSelected;
  final bool isMatched;
  final bool isDisabled;
  final bool isTarget;
  final bool isOperator;
  final VoidCallback? onTap;

  const GridSquare({
    super.key,
    required this.text,
    this.isSelected = false,
    this.isMatched = false,
    this.isDisabled = false,
    this.isTarget = false,
    this.isOperator = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor = Colors.white;
    Color textColor = Colors.black87;
    Color borderColor = Colors.grey.shade300;

    if (isTarget) {
      if (isMatched) {
        bgColor = Colors.amber.shade400;
        textColor = Colors.black;
        borderColor = Colors.amber.shade600;
      } else {
        bgColor = Colors.deepPurple.shade50;
        textColor = Colors.deepPurple;
        borderColor = Colors.deepPurple.shade200;
      }
    } else if (isSelected) {
      bgColor = Colors.blue.shade500;
      textColor = Colors.white;
      borderColor = Colors.blue.shade700;
    } else if (isDisabled) {
      bgColor = Colors.grey.shade100;
      textColor = Colors.grey.shade400;
      borderColor = Colors.grey.shade200;
    }

    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 2),
          boxShadow: [
            if (!isDisabled && !isTarget)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}
