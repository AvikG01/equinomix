import 'dart:ui';
import 'package:alpha/services.dart';
import 'package:alpha/styles.dart';
import 'package:alpha/ui/common/alpha_alert_dialog.dart';
import 'package:alpha/ui/common/alpha_snackbar.dart';
import 'package:alpha/ui/common/alpha_title.dart';
import 'package:alpha/ui/common/should_render_widget.dart';
import 'package:alpha/ui/screens/auth/auth_badge.dart';
import 'package:flutter/material.dart';

class AlphaScaffold extends StatefulWidget {
  final String title;
  final Color? titleColor;
  final bool useDefaultPadding;
  final MainAxisAlignment? mainAxisAlignment;
  final void Function()? onTapBack;
  final Widget? next;
  final String? landingMessage;
  final AlphaDialogBuilder? landingDialog;
  final List<Widget> children;
  final Color? backgroundColor;

  const AlphaScaffold({
    super.key,
    required this.title,
    this.titleColor,
    this.useDefaultPadding = false,
    this.mainAxisAlignment,
    this.onTapBack,
    this.next,
    this.landingMessage,
    this.landingDialog,
    required this.children,
    this.backgroundColor,
  });

  static AlphaScaffoldState of(BuildContext context) {
    AlphaScaffoldState? result =
        context.findAncestorStateOfType<AlphaScaffoldState>();

    if (result == null) {
      throw FlutterError.fromParts(<DiagnosticsNode>[
        ErrorSummary(
          'AlphaScaffold.of() called with a context that does not contain an AlphaScaffold.',
        ),
      ]);
    }

    return result;
  }

  @override
  State<AlphaScaffold> createState() => AlphaScaffoldState();
}

class AlphaScaffoldState extends State<AlphaScaffold>
    with SingleTickerProviderStateMixin {
  AlphaDialogBuilder _dialogBuilder =
      const AlphaDialogBuilder(title: "", child: SizedBox());

  bool _showAlphaDialog = false;
  final ScrollController _scrollController = ScrollController();
  late final AnimationController _snackbarController;
  String _snackbarMessage = "";

  void showSnackbar({
    required String message,
    Duration duration = const Duration(seconds: 2),
  }) {
    if (_snackbarController.isAnimating) return;
    setState(() => _snackbarMessage = message);
    _snackbarController.forward();
    Future.delayed(duration, () {
      if (mounted) dismissSnackbar();
    });
  }

  void dismissSnackbar() {
    if (_snackbarController.isCompleted || _snackbarController.isAnimating) {
      _snackbarController.reverse();
    }
  }

  void showDialog(AlphaDialogBuilder builder) {
    if (_showAlphaDialog) {
      dismissDialog();
      Future.delayed(Durations.medium1, () => showDialog(builder));
      return;
    }

    setState(() {
      _dialogBuilder = builder;
      _showAlphaDialog = true;
    });
  }

  void dismissDialog() {
    setState(() => _showAlphaDialog = false);
  }

  @override
  void initState() {
    _snackbarController = AnimationController(vsync: this);

    if (widget.landingMessage != null) {
      Future.delayed(
        const Duration(milliseconds: 500),
        () => showSnackbar(
          message: widget.landingMessage!,
          duration: const Duration(seconds: 3),
        ),
      );
    }

    if (widget.landingDialog != null) {
      AlphaDialogBuilder oldDialog = widget.landingDialog!;
      AlphaDialogBuilder dialog = AlphaDialogBuilder(
        title: oldDialog.title,
        child: oldDialog.child,
        next: oldDialog.next == null
            ? null
            : DialogButtonData(
                title: oldDialog.next!.title,
                width: oldDialog.next!.width,
                height: oldDialog.next!.height,
                onTap: oldDialog.next!.onTap ?? () => dismissDialog(),
              ),
        cancel: oldDialog.cancel == null
            ? null
            : DialogButtonData(
                title: oldDialog.cancel!.title,
                width: oldDialog.cancel!.width,
                height: oldDialog.cancel!.height,
                onTap: oldDialog.cancel!.onTap ?? () => dismissDialog(),
              ),
      );

      Future.delayed(
        const Duration(milliseconds: 250),
        () => showDialog(dialog),
      );
    }
    super.initState();
  }

  @override
  void dispose() {
    _snackbarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: widget.backgroundColor ?? EquinomixColors.bgVoid,
      body: Stack(
        children: <Widget>[
          // Ambient cosmic background glow effects
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 450,
              height: 450,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    EquinomixColors.cyan.withOpacity(0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -150,
            right: -150,
            child: Container(
              width: 550,
              height: 550,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    EquinomixColors.violet.withOpacity(0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Main Viewport Container
          Column(
            children: <Widget>[
              // Top Futuristic Command Bar
              _EquinomixTopCommandBar(
                title: widget.title,
                titleColor: widget.titleColor,
                onTapBack: widget.onTapBack,
              ),

              // Content stage
              Expanded(
                child: Stack(
                  children: [
                    SizedBox.expand(
                      child: Padding(
                        padding: widget.useDefaultPadding
                            ? const EdgeInsets.symmetric(horizontal: 40.0)
                            : EdgeInsets.zero,
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 90.0),
                            child: Column(
                              mainAxisAlignment:
                                  widget.mainAxisAlignment ?? MainAxisAlignment.start,
                              children: widget.children,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (widget.next != null)
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 40.0, bottom: 25.0),
                          child: widget.next,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),

          // Cyber floating snackbar
          _AlphaScaffoldSnackbar(
            snackbarMessage: _snackbarMessage,
            snackbarController: _snackbarController,
          ),

          // Backdrop blur modal overlay
          if (_showAlphaDialog)
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
                child: Container(
                  color: Colors.black.withOpacity(0.55),
                ),
              ),
            ),

          // Animated Dialog Sheet
          _AlphaScaffoldDialog(
            controller: _scrollController,
            showAlphaDialog: _showAlphaDialog,
            dialogBuilder: _dialogBuilder,
          ),
        ],
      ),
    );
  }
}

class _EquinomixTopCommandBar extends StatelessWidget {
  final String title;
  final Color? titleColor;
  final void Function()? onTapBack;

  const _EquinomixTopCommandBar({
    required this.title,
    this.titleColor,
    required this.onTapBack,
  });

  @override
  Widget build(BuildContext context) {
    bool hasGame = false;
    try {
      hasGame = playerManager.getPlayerCount() > 0;
    } catch (_) {}

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: EquinomixColors.bgDark.withOpacity(0.85),
        border: const Border(
          bottom: BorderSide(color: EquinomixColors.borderGlass, width: 1.0),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: <Widget>[
            // Back action or brand logo
            if (onTapBack != null)
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: EquinomixColors.cyan, size: 22.0),
                onPressed: onTapBack,
                tooltip: "Return",
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6.0),
                  color: EquinomixColors.cyan.withOpacity(0.12),
                  border: Border.all(
                      color: EquinomixColors.cyan.withOpacity(0.3), width: 1.0),
                ),
                child: const Text(
                  "UNESCO EQUINOMIX",
                  style: TextStyle(
                    fontFamily: "LexendMega",
                    fontSize: 10.0,
                    fontWeight: FontWeight.w800,
                    color: EquinomixColors.cyan,
                    letterSpacing: 1.0,
                  ),
                ),
              ),

            const SizedBox(width: 14.0),

            // Main screen title
            Expanded(
              child: Text(
                title.toUpperCase(),
                style: TextStyle(
                  fontFamily: "LexendMega",
                  fontSize: 20.0,
                  fontWeight: FontWeight.w800,
                  color: titleColor ?? Colors.white,
                  letterSpacing: 1.5,
                ),
              ),
            ),

            // Live Game State Capsule (if game in progress)
            if (hasGame) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                decoration: BoxDecoration(
                  color: EquinomixColors.bgSurfaceGlass,
                  borderRadius: BorderRadius.circular(20.0),
                  border: Border.all(
                    color: EquinomixColors.borderGlassHover,
                    width: 1.0,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8.0,
                      height: 8.0,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: EquinomixColors.emerald,
                        boxShadow: [
                          BoxShadow(
                            color: EquinomixColors.emerald,
                            blurRadius: 6.0,
                          )
                        ],
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    Text(
                      "RND ${gameManager.round}",
                      style: const TextStyle(
                        fontFamily: "JetBrains Mono",
                        fontSize: 12.0,
                        fontWeight: FontWeight.w700,
                        color: EquinomixColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                      decoration: BoxDecoration(
                        color: EquinomixColors.gold.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4.0),
                      ),
                      child: Text(
                        economyManager.currentCycle.name.toUpperCase(),
                        style: const TextStyle(
                          fontFamily: "Plus Jakarta Sans",
                          fontSize: 10.0,
                          fontWeight: FontWeight.w800,
                          color: EquinomixColors.gold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(width: 14.0),

            // Enterprise Authentication Session Status Badge
            const AuthSessionBadge(),
          ],
        ),
      ),
    );
  }
}

class _AlphaScaffoldSnackbar extends StatelessWidget {
  final String snackbarMessage;
  final AnimationController snackbarController;

  const _AlphaScaffoldSnackbar({
    required this.snackbarMessage,
    required this.snackbarController,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: AlphaSnackbar(
        message: snackbarMessage,
        controller: snackbarController,
      ),
    );
  }
}

class _AlphaScaffoldDialog extends StatelessWidget {
  final AlphaDialogBuilder dialogBuilder;
  final bool showAlphaDialog;
  final ScrollController controller;

  const _AlphaScaffoldDialog({
    required this.controller,
    required this.showAlphaDialog,
    required this.dialogBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 40.0),
      child: Align(
        alignment: Alignment.center,
        child: AlphaAlertDialog(
          scollController: controller,
          title: dialogBuilder.title,
          show: showAlphaDialog,
          next: dialogBuilder.next,
          cancel: dialogBuilder.cancel,
          child: dialogBuilder.child,
        ),
      ),
    );
  }
}

class AlphaDialogBuilder {
  final String title;
  final Widget child;
  final double? height;
  final DialogButtonData? next;
  final DialogButtonData? cancel;

  static dismissable({
    required String title,
    required String dismissText,
    double width = 320.0,
    required Widget child,
  }) {
    return AlphaDialogBuilder(
      title: title,
      child: child,
      next: DialogButtonData(title: dismissText, width: width),
    );
  }

  const AlphaDialogBuilder({
    required this.title,
    required this.child,
    this.height,
    this.next,
    this.cancel,
  });
}
