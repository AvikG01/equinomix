import 'package:alpha/styles.dart';
import 'package:flutter/material.dart';

/// Futuristic Display Title matching the EQUINOMIX UNESCO design system.
class AlphaTitle extends StatelessWidget {
  final String text;
  final double? fontSize;
  final Color? color;
  final Offset? shadowOffset;
  final double? strokeWidth;

  const AlphaTitle(
    this.text, {
    super.key,
    this.color,
    this.fontSize,
    this.shadowOffset,
    this.strokeWidth,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? EquinomixColors.cyan;
    final size = fontSize ?? 28.0;

    return Text(
      text.toUpperCase(),
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: "LexendMega",
        fontSize: size,
        fontWeight: FontWeight.w900,
        letterSpacing: 2.0,
        color: effectiveColor,
        shadows: [
          Shadow(
            color: effectiveColor.withOpacity(0.55),
            blurRadius: 18.0,
            offset: const Offset(0, 2.0),
          ),
          const Shadow(
            color: Colors.black,
            blurRadius: 8.0,
            offset: Offset(0, 4.0),
          )
        ],
      ),
    );
  }
}
