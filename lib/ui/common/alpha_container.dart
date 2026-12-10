import 'package:alpha/styles.dart';
import 'package:flutter/material.dart';

/// Futuristic Glassmorphic Container matching the EQUINOMIX UNESCO design system.
class AlphaContainer extends StatelessWidget {
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Alignment alignment;
  final Offset? shadowOffset;
  final Widget? child;

  const AlphaContainer({
    super.key,
    this.width,
    this.height,
    this.padding,
    this.color,
    this.shadowOffset,
    this.alignment = Alignment.topLeft,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: padding,
      alignment: alignment,
      decoration: BoxDecoration(
        color: color ?? EquinomixColors.bgSurfaceGlass,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: EquinomixColors.borderGlass,
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 18.0,
            offset: Offset(0, 6.0),
          ),
          BoxShadow(
            color: Color(0x0A00E5FF),
            blurRadius: 10.0,
            spreadRadius: 1.0,
          )
        ],
      ),
      child: child,
    );
  }
}

/// Animated glassmorphic container with smooth transitions.
class AlphaAnimatedContainer extends AlphaContainer {
  final Duration duration;
  final Curve curve;

  const AlphaAnimatedContainer({
    super.key,
    this.duration = const Duration(milliseconds: 180),
    this.curve = Curves.easeOutCubic,
    super.width,
    super.height,
    super.color,
    super.shadowOffset,
    super.padding,
    required super.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: duration,
      curve: curve,
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? EquinomixColors.bgSurfaceGlass,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: EquinomixColors.borderGlass,
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 18.0,
            offset: Offset(0, 6.0),
          ),
        ],
      ),
      child: child,
    );
  }
}
