import 'package:alpha/styles.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';

/// Futuristic animated cyber button matching the EQUINOMIX UNESCO design system.
class AlphaButton extends StatefulWidget {
  final double width, height;
  final String title;
  final double? fontSize;
  final Color? color;
  final IconData? icon;
  final bool? disableIcon;
  final bool disabled;
  final void Function()? onTap;
  final void Function()? onTapDisabled;

  const AlphaButton({
    super.key,
    required this.width,
    this.height = 62.0,
    required this.title,
    this.color,
    this.icon,
    this.disabled = false,
    this.onTap,
    this.onTapDisabled,
    this.fontSize,
    this.disableIcon,
  });

  static AlphaButton next({void Function()? onTap}) {
    return AlphaButton(
      width: 200.0,
      height: 62.0,
      title: "Continue",
      icon: Icons.arrow_forward_rounded,
      onTap: onTap,
    );
  }

  @override
  State<AlphaButton> createState() => _AlphaButtonState();
}

class _AlphaButtonState extends State<AlphaButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = widget.color ?? EquinomixColors.cyan;

    return MouseRegion(
      cursor: widget.disabled ? SystemMouseCursors.basic : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _hover = true),
        onTapCancel: () => setState(() => _hover = false),
        onTapUp: (_) => setState(() => _hover = false),
        onTap: !widget.disabled ? widget.onTap : widget.onTapDisabled,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 8.0),
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.0),
            gradient: !widget.disabled
                ? LinearGradient(
                    colors: [
                      effectiveColor.withOpacity(_hover ? 0.35 : 0.22),
                      effectiveColor.withOpacity(_hover ? 0.18 : 0.08),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : const LinearGradient(
                    colors: [
                      Color(0x3364748B),
                      Color(0x1A64748B),
                    ],
                  ),
            border: Border.all(
              color: !widget.disabled
                  ? (_hover ? effectiveColor : effectiveColor.withOpacity(0.55))
                  : EquinomixColors.textMuted.withOpacity(0.3),
              width: _hover ? 2.0 : 1.5,
            ),
            boxShadow: [
              if (!widget.disabled)
                BoxShadow(
                  color: effectiveColor.withOpacity(_hover ? 0.45 : 0.20),
                  blurRadius: _hover ? 18.0 : 8.0,
                  spreadRadius: _hover ? 2.0 : 0.0,
                  offset: const Offset(0, 3.0),
                ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: AutoSizeText(
                  widget.title.toUpperCase(),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: "LexendMega",
                    fontWeight: FontWeight.w800,
                    fontSize: widget.fontSize ?? 17.0,
                    letterSpacing: 1.2,
                    color: !widget.disabled
                        ? (_hover ? Colors.white : effectiveColor)
                        : EquinomixColors.textMuted,
                  ),
                ),
              ),
              if (widget.disableIcon != true) ...[
                const SizedBox(width: 8.0),
                Icon(
                  widget.icon ?? Icons.arrow_forward_rounded,
                  size: 24.0,
                  color: !widget.disabled
                      ? (_hover ? Colors.white : effectiveColor)
                      : EquinomixColors.textMuted,
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }
}
