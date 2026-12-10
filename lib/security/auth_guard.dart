import 'package:alpha/security/auth_service.dart';
import 'package:alpha/security/auth_user.dart';
import 'package:alpha/styles.dart';
import 'package:alpha/ui/common/alpha_button.dart';
import 'package:alpha/ui/screens/auth/auth_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

typedef ProtectedWidgetBuilder = Widget Function(BuildContext context);

class AuthGuard extends StatelessWidget {
  final Widget? child;
  final ProtectedWidgetBuilder? builder;
  final List<AuthRole>? requiredRoles;
  final String? restrictedResourceName;

  const AuthGuard({
    super.key,
    this.child,
    this.builder,
    this.requiredRoles,
    this.restrictedResourceName,
  }) : assert(child != null || builder != null,
            "Either child or builder must be provided to AuthGuard");

  /// Factory constructor for lazy-loaded protected screens
  factory AuthGuard.lazy({
    Key? key,
    required ProtectedWidgetBuilder builder,
    List<AuthRole>? requiredRoles,
    String? resourceName,
  }) {
    return AuthGuard(
      key: key,
      builder: builder,
      requiredRoles: requiredRoles,
      restrictedResourceName: resourceName,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthService.instance,
      builder: (context, _) {
        final auth = AuthService.instance;

        // 1. Not authenticated
        if (!auth.isAuthenticated) {
          return _AuthBarrierView(
            resourceName: restrictedResourceName,
          );
        }

        // 2. Role-based Access Control (RBAC) check
        final user = auth.currentUser!;
        if (requiredRoles != null && !requiredRoles!.contains(user.role)) {
          return _InsufficientClearanceView(
            user: user,
            requiredRoles: requiredRoles!,
            resourceName: restrictedResourceName,
          );
        }

        // 3. Authorized access granted - evaluate child or lazy builder
        if (builder != null) {
          return builder!(context);
        }
        return child!;
      },
    );
  }
}

class _AuthBarrierView extends StatefulWidget {
  final String? resourceName;

  const _AuthBarrierView({this.resourceName});

  @override
  State<_AuthBarrierView> createState() => _AuthBarrierViewState();
}

class _AuthBarrierViewState extends State<_AuthBarrierView> {
  bool _isSigningIn = false;

  Future<void> _handleQuickSso(DemoAuthPreset preset) async {
    setState(() => _isSigningIn = true);
    await AuthService.instance.loginWithPreset(preset);
    if (mounted) {
      setState(() => _isSigningIn = false);
    }
  }

  void _openFullAuthPortal() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const AuthScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.resourceName ?? "Secured Simulation Environment";

    return Scaffold(
      backgroundColor: EquinomixColors.bgVoid,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 680),
            padding: const EdgeInsets.all(36.0),
            decoration: BoxDecoration(
              color: EquinomixColors.bgSurfaceGlass,
              borderRadius: BorderRadius.circular(24.0),
              border: Border.all(
                color: EquinomixColors.coral.withOpacity(0.5),
                width: 1.5,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33FF4B72),
                  blurRadius: 30.0,
                  spreadRadius: 2.0,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Top Security Shield Icon
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: EquinomixColors.coral.withOpacity(0.12),
                    border: Border.all(
                      color: EquinomixColors.coral,
                      width: 2.0,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x44FF4B72),
                        blurRadius: 20.0,
                      )
                    ],
                  ),
                  child: const Icon(
                    Icons.lock_person_rounded,
                    color: EquinomixColors.coral,
                    size: 38,
                  ),
                ),
                const SizedBox(height: 20),

                // Pill label
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: EquinomixColors.coral.withOpacity(0.15),
                    border: Border.all(
                      color: EquinomixColors.coral.withOpacity(0.4),
                      width: 1,
                    ),
                  ),
                  child: const Text(
                    "ZERO-TRUST IDENTITY GUARD • 401 UNAUTHORIZED",
                    style: TextStyle(
                      fontFamily: "LexendMega",
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: EquinomixColors.coral,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Heading
                Text(
                  "AUTHENTICATION REQUIRED".toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: "LexendMega",
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 10),

                Text(
                  "Access to '$title' is protected by the UNESCO Equinomix Enterprise Security Tier. An active OpenID Connect or verified JWT token is mandatory.",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: "Plus Jakarta Sans",
                    fontSize: 14,
                    color: EquinomixColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),

                if (AuthService.instance.errorMessage != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: EquinomixColors.coral.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: EquinomixColors.coral.withOpacity(0.4)),
                    ),
                    child: Text(
                      AuthService.instance.errorMessage!,
                      style: const TextStyle(
                        fontFamily: "Plus Jakarta Sans",
                        color: EquinomixColors.coral,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                // Fast SSO Triggers
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "INSTANT VERIFIED SSO CLEARANCE:",
                    style: TextStyle(
                      fontFamily: "LexendMega",
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: EquinomixColors.cyan,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Single Sign-on buttons
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    _QuickSsoButton(
                      label: "Alex Rivera (MIT Student)",
                      institution: "Microsoft 365 Education",
                      icon: Icons.school_rounded,
                      color: EquinomixColors.cyan,
                      isLoading: _isSigningIn,
                      onTap: () => _handleQuickSso(DemoAuthPreset.mitStudent),
                    ),
                    _QuickSsoButton(
                      label: "Dr. Elena Vance (UNESCO Fellow)",
                      institution: "Google Workspace for Edu",
                      icon: Icons.account_balance_rounded,
                      color: EquinomixColors.emerald,
                      isLoading: _isSigningIn,
                      onTap: () => _handleQuickSso(DemoAuthPreset.unescoFellow),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Launch Full IAM Portal
                AlphaButton(
                  width: double.infinity,
                  height: 52,
                  title: "Open Enterprise IAM Portal / Custom JWT",
                  color: EquinomixColors.violet,
                  icon: Icons.vpn_key_rounded,
                  onTap: _openFullAuthPortal,
                ),
                const SizedBox(height: 16),

                // Cancel / Back
                TextButton.icon(
                  onPressed: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    }
                  },
                  icon: const Icon(Icons.arrow_back,
                      size: 16, color: EquinomixColors.textMuted),
                  label: const Text(
                    "Return to Public Terminal",
                    style: TextStyle(
                      fontFamily: "Plus Jakarta Sans",
                      fontSize: 13,
                      color: EquinomixColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.95, 0.95)),
        ),
      ),
    );
  }
}

class _QuickSsoButton extends StatelessWidget {
  final String label;
  final String institution;
  final IconData icon;
  final Color color;
  final bool isLoading;
  final VoidCallback onTap;

  const _QuickSsoButton({
    required this.label,
    required this.institution,
    required this.icon,
    required this.color,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isLoading ? null : onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 290,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: EquinomixColors.bgDark,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: color.withOpacity(0.5),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.15),
              blurRadius: 10,
            )
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.15),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontFamily: "Plus Jakarta Sans",
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    institution,
                    style: TextStyle(
                      fontFamily: "JetBrains Mono",
                      fontSize: 10,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: EquinomixColors.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _InsufficientClearanceView extends StatelessWidget {
  final AuthUser user;
  final List<AuthRole> requiredRoles;
  final String? resourceName;

  const _InsufficientClearanceView({
    required this.user,
    required this.requiredRoles,
    this.resourceName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EquinomixColors.bgVoid,
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 580),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: EquinomixColors.bgSurfaceGlass,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: EquinomixColors.gold.withOpacity(0.6)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.gpp_bad_rounded,
                  color: EquinomixColors.gold, size: 48),
              const SizedBox(height: 16),
              const Text(
                "403 FORBIDDEN • INSUFFICIENT CLEARANCE",
                style: TextStyle(
                  fontFamily: "LexendMega",
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: EquinomixColors.gold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Your role '${user.role.label}' does not have sufficient security privileges for ${resourceName ?? 'this resource'}.",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: "Plus Jakarta Sans",
                  color: EquinomixColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 24),
              AlphaButton(
                width: 240.0,
                title: "Switch Identity",
                color: EquinomixColors.cyan,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const AuthScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
