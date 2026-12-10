import 'package:alpha/security/auth_guard.dart';
import 'package:alpha/security/auth_service.dart';
import 'package:alpha/security/auth_user.dart';
import 'package:alpha/ui/common/alpha_scaffold.dart';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';

extension PrettyFormatNumber on double {
  String get prettyCurrency =>
      NumberFormat.currency(symbol: "\$", decimalDigits: 2).format(this);
}

extension GetScreenDimensions on BuildContext {
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;
}

extension ShowDismissDialog on BuildContext {
  void showDialog(AlphaDialogBuilder builder) =>
      AlphaScaffold.of(this).showDialog(builder);
  void dismissDialog() => AlphaScaffold.of(this).dismissDialog();
}

extension ShowDismissAlphaSnackbar on BuildContext {
  void showSnackbar(
          {required String message,
          Duration duration = const Duration(seconds: 1)}) =>
      AlphaScaffold.of(this).showSnackbar(message: message, duration: duration);
}

bool _isProtectedScreen(Widget screen) {
  if (screen is AuthGuard) return false;
  final typeName = screen.runtimeType.toString();
  return typeName.contains("Dashboard") ||
      typeName.contains("Business") ||
      typeName.contains("RealEstate") ||
      typeName.contains("Education") ||
      typeName.contains("Investments") ||
      typeName.contains("Assets") ||
      typeName.contains("Budgeting") ||
      typeName.contains("Career") ||
      typeName.contains("Opportunity") ||
      typeName.contains("PersonalLife");
}

Widget _wrapProtectedIfNeeded(Widget screen) {
  if (_isProtectedScreen(screen)) {
    return AuthGuard(
      restrictedResourceName: screen.runtimeType.toString(),
      child: screen,
    );
  }
  return screen;
}

extension Navigation on BuildContext {
  void navigateAndPopTo(Widget screen) {
    final destination = _wrapProtectedIfNeeded(screen);
    Navigator.of(this).pushAndRemoveUntil(
      CupertinoPageRoute(builder: (BuildContext context) => destination),
      (route) => false,
    );
  }

  void navigateTo(Widget screen) {
    final destination = _wrapProtectedIfNeeded(screen);
    Navigator.of(this).push(
      CupertinoPageRoute(builder: (BuildContext context) => destination),
    );
  }

  /// Explicitly routes to a strictly guarded screen requiring authenticated session
  void navigateToProtected(
    Widget screen, {
    List<AuthRole>? requiredRoles,
    String? resourceName,
  }) {
    Navigator.of(this).push(
      CupertinoPageRoute(
        builder: (BuildContext context) => AuthGuard(
          requiredRoles: requiredRoles,
          restrictedResourceName: resourceName ?? screen.runtimeType.toString(),
          child: screen,
        ),
      ),
    );
  }

  /// Lazy protected navigation: builder is only evaluated after successful authentication
  void navigateToLazyProtected(
    ProtectedWidgetBuilder builder, {
    List<AuthRole>? requiredRoles,
    String? resourceName,
  }) {
    Navigator.of(this).push(
      CupertinoPageRoute(
        builder: (BuildContext context) => AuthGuard.lazy(
          builder: builder,
          requiredRoles: requiredRoles,
          resourceName: resourceName,
        ),
      ),
    );
  }

  void navigateAndPopToLazyProtected(
    ProtectedWidgetBuilder builder, {
    List<AuthRole>? requiredRoles,
    String? resourceName,
  }) {
    Navigator.of(this).pushAndRemoveUntil(
      CupertinoPageRoute(
        builder: (BuildContext context) => AuthGuard.lazy(
          builder: builder,
          requiredRoles: requiredRoles,
          resourceName: resourceName,
        ),
      ),
      (route) => false,
    );
  }
}
