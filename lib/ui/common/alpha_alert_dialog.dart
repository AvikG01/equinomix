import 'dart:ui';
import 'package:alpha/styles.dart';
import 'package:alpha/ui/common/alpha_button.dart';
import 'package:alpha/ui/common/alpha_scaffold.dart';
import 'package:alpha/ui/common/alpha_scrollbar.dart';
import 'package:alpha/ui/common/should_render_widget.dart';
import 'package:flutter/material.dart';

class AlphaAlertDialog extends StatelessWidget {
  final ScrollController scollController;
  final String title;
  final DialogButtonData? next;
  final DialogButtonData? cancel;
  final Widget child;
  final bool show;
  final double? height;

  const AlphaAlertDialog({
    super.key,
    required this.title,
    required this.child,
    required this.scollController,
    this.next,
    this.cancel,
    this.height,
    this.show = false,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20.0),
      child: AnimatedContainer(
        margin: show ? const EdgeInsets.all(10.0) : EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 0.0, minHeight: 0.0),
        duration: show ? const Duration(milliseconds: 300) : Durations.short4,
        curve: Curves.easeOutCubic,
        width: show ? 680.0 : 0.0,
        height: show ? (height ?? 450.0) : 0.0,
        padding: const EdgeInsets.all(22.0),
        decoration: BoxDecoration(
          color: EquinomixColors.bgSurfaceElevated,
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(
            color: EquinomixColors.borderNeonCyan.withOpacity(0.5),
            width: 1.5,
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black87,
              blurRadius: 30.0,
              spreadRadius: 5.0,
              offset: Offset(0, 10.0),
            ),
            BoxShadow(
              color: Color(0x2200E5FF),
              blurRadius: 20.0,
              spreadRadius: 1.0,
            ),
          ],
        ),
        child: RenderIfTrue(
          condition: show,
          child: FittedBox(
            fit: BoxFit.contain,
            child: _AlertDialogContents(
              title: title,
              next: next,
              cancel: cancel,
              scrollController: scollController,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class DialogButtonData {
  final String title;
  final double width;
  final double height;
  final void Function()? onTap;

  const DialogButtonData({
    required this.title,
    this.width = 280.0,
    this.height = 58.0,
    this.onTap,
  });

  static DialogButtonData cancel(BuildContext context) => DialogButtonData(
      title: "Dismiss",
      onTap: () {
        final scaffoldState =
            context.findAncestorStateOfType<AlphaScaffoldState>();
        if (scaffoldState != null) {
          scaffoldState.dismissDialog();
        } else {
          Navigator.of(context).maybePop();
        }
      });

  static DialogButtonData confirm({void Function()? onTap}) =>
      DialogButtonData(title: "Confirm Action", onTap: onTap);
}

class _AlertDialogContents extends StatelessWidget {
  final String title;
  final DialogButtonData? next;
  final DialogButtonData? cancel;
  final ScrollController scrollController;
  final Widget child;

  const _AlertDialogContents({
    required this.title,
    required this.next,
    required this.cancel,
    required this.scrollController,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 630.0, maxHeight: 400.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          // Header with cyber pill
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 8.0,
                height: 8.0,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: EquinomixColors.cyan,
                  boxShadow: [
                    BoxShadow(color: EquinomixColors.cyan, blurRadius: 6.0),
                  ],
                ),
              ),
              const SizedBox(width: 10.0),
              Text(
                title.toUpperCase(),
                style: const TextStyle(
                  fontFamily: "LexendMega",
                  fontWeight: FontWeight.w800,
                  fontSize: 22.0,
                  letterSpacing: 1.5,
                  color: EquinomixColors.cyan,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16.0),
          Expanded(
            child: AlphaScrollbar(
              controller: scrollController,
              child: SingleChildScrollView(
                controller: scrollController,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: child,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (cancel != null) ...[
                AlphaButton(
                  width: cancel!.width,
                  height: cancel!.height,
                  title: cancel!.title,
                  color: EquinomixColors.textMuted,
                  onTap: cancel!.onTap,
                ),
                const SizedBox(width: 18.0),
              ],
              if (next != null)
                AlphaButton(
                  width: next!.width,
                  height: next!.height,
                  title: next!.title,
                  color: EquinomixColors.cyan,
                  onTap: next!.onTap,
                ),
            ],
          )
        ],
      ),
    );
  }
}
