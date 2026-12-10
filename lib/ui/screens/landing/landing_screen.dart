import 'package:alpha/extensions.dart';
import 'package:alpha/main.dart';
import 'package:alpha/security/auth_service.dart';
import 'package:alpha/styles.dart';
import 'package:alpha/ui/common/alpha_button.dart';
import 'package:alpha/ui/common/alpha_scaffold.dart';
import 'package:alpha/ui/screens/auth/auth_screen.dart';
import 'package:alpha/ui/screens/dashboard/dashboard_screen.dart';
import 'package:alpha/ui/screens/landing/dialog/about_dialog.dart';
import 'package:flutter/material.dart';

class LandingScreen extends StatelessWidget {
  final void Function()? onTapNext;
  const LandingScreen({super.key, this.onTapNext});

  void _handleShowAboutDialog(BuildContext context) {
    context.showDialog(buildAboutGameDialog(context, () {
      context.dismissDialog();
    }));
  }

  @override
  Widget build(BuildContext context) {
    return AlphaScaffold(
      title: "UNESCO INITIATIVE",
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20.0),

              // UNESCO Pill Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                decoration: BoxDecoration(
                  color: EquinomixColors.cyan.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(30.0),
                  border: Border.all(
                    color: EquinomixColors.cyan.withOpacity(0.4),
                    width: 1.5,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x3300E5FF),
                      blurRadius: 12.0,
                    )
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8.0,
                      height: 8.0,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: EquinomixColors.cyan,
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    const Text(
                      "UNITED NATIONS 2030 AGENDA • FINANCIAL LITERACY SANDBOX",
                      style: TextStyle(
                        fontFamily: "Plus Jakarta Sans",
                        fontWeight: FontWeight.w800,
                        fontSize: 11.0,
                        letterSpacing: 1.2,
                        color: EquinomixColors.cyan,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18.0),

              // Title
              const Text(
                "EQUINOMIX 2030",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: "LexendMega",
                  fontWeight: FontWeight.w900,
                  fontSize: 48.0,
                  letterSpacing: 3.0,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Color(0x8800E5FF),
                      blurRadius: 30.0,
                      offset: Offset(0, 4.0),
                    ),
                    Shadow(
                      color: Colors.black,
                      blurRadius: 10.0,
                      offset: Offset(0, 6.0),
                    )
                  ],
                ),
              ),

              const SizedBox(height: 6.0),

              const Text(
                "Global Sustainable Economic Simulator & Financial Literacy Sandbox",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: "Plus Jakarta Sans",
                  fontWeight: FontWeight.w500,
                  fontSize: 16.0,
                  color: EquinomixColors.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),

              const SizedBox(height: 24.0),

              // SDG Indicators Bar
              const Wrap(
                spacing: 14.0,
                runSpacing: 10.0,
                alignment: WrapAlignment.center,
                children: [
                  _SdgChip(
                    tag: "SDG 4",
                    label: "Quality Education",
                    color: EquinomixColors.violet,
                  ),
                  _SdgChip(
                    tag: "SDG 8",
                    label: "Decent Work & Growth",
                    color: EquinomixColors.emerald,
                  ),
                  _SdgChip(
                    tag: "SDG 12",
                    label: "Responsible Consumption",
                    color: EquinomixColors.gold,
                  ),
                ],
              ),

              const SizedBox(height: 36.0),

              // Hero Interactive Logo / Visual - EQUINOMIX UNESCO Badge
              const _EquinomixHeroBadge(),

              const SizedBox(height: 36.0),

              // Action Buttons
              ListenableBuilder(
                listenable: AuthService.instance,
                builder: (context, _) {
                  final auth = AuthService.instance;
                  final isAuth = auth.isAuthenticated;

                  return Wrap(
                    spacing: 16.0,
                    runSpacing: 16.0,
                    alignment: WrapAlignment.center,
                    children: [
                      if (isAuth) ...[
                        AlphaButton(
                          width: 290.0,
                          title: "Executive Dashboard",
                          color: EquinomixColors.emerald,
                          icon: Icons.rocket_launch_rounded,
                          onTap: () {
                            context.navigateAndPopTo(DashboardScreen());
                          },
                        ),
                        AlphaButton(
                          width: 240.0,
                          title: "SSO Identity",
                          color: EquinomixColors.cyan,
                          icon: Icons.badge_rounded,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (context) => const AuthScreen()),
                            );
                          },
                        ),
                      ] else ...[
                        AlphaButton(
                          width: 290.0,
                          title: "Enterprise SSO Login",
                          color: EquinomixColors.cyan,
                          icon: Icons.verified_user_rounded,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (context) => const AuthScreen()),
                            );
                          },
                        ),
                        AlphaButton(
                          width: 240.0,
                          title: "Enter Sandbox",
                          color: EquinomixColors.textSecondary,
                          icon: Icons.play_arrow_rounded,
                          onTap: onTapNext,
                        ),
                      ],
                      Builder(
                        builder: (context) => AlphaButton(
                          width: 180.0,
                          title: "About",
                          color: EquinomixColors.textMuted,
                          icon: Icons.info_outline_rounded,
                          onTap: () => _handleShowAboutDialog(context),
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 30.0),

              const Text(
                version,
                style: TextStyle(
                  fontFamily: "JetBrains Mono",
                  fontSize: 12.0,
                  color: EquinomixColors.textMuted,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SdgChip extends StatelessWidget {
  final String tag;
  final String label;
  final Color color;

  const _SdgChip({
    required this.tag,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(color: color.withOpacity(0.4), width: 1.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4.0),
            ),
            child: Text(
              tag,
              style: const TextStyle(
                fontFamily: "Plus Jakarta Sans",
                fontWeight: FontWeight.w900,
                fontSize: 10.0,
                color: Colors.black,
              ),
            ),
          ),
          const SizedBox(width: 8.0),
          Text(
            label,
            style: TextStyle(
              fontFamily: "Plus Jakarta Sans",
              fontWeight: FontWeight.w700,
              fontSize: 12.0,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _EquinomixHeroBadge extends StatelessWidget {
  const _EquinomixHeroBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 340.0),
      padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 14.0),
      decoration: BoxDecoration(
        color: EquinomixColors.bgSurfaceGlass,
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(
          color: EquinomixColors.cyan.withValues(alpha: 0.35),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: EquinomixColors.cyan.withValues(alpha: 0.15),
            blurRadius: 30.0,
            offset: const Offset(0, 8.0),
          ),
          const BoxShadow(
            color: Color(0x66000000),
            blurRadius: 20.0,
            offset: Offset(0, 8.0),
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [
                      EquinomixColors.cyan,
                      EquinomixColors.emerald,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: EquinomixColors.cyan.withValues(alpha: 0.5),
                      blurRadius: 16.0,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.public_rounded,
                  size: 24.0,
                  color: Colors.black,
                ),
              ),
              const SizedBox(width: 12.0),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "EQUINOMIX",
                    style: TextStyle(
                      fontFamily: "LexendMega",
                      fontWeight: FontWeight.w900,
                      fontSize: 18.0,
                      letterSpacing: 2.0,
                      color: Colors.white,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        "2030",
                        style: TextStyle(
                          fontFamily: "LexendMega",
                          fontWeight: FontWeight.w900,
                          fontSize: 14.0,
                          letterSpacing: 2.0,
                          color: EquinomixColors.cyan,
                        ),
                      ),
                      const SizedBox(width: 6.0),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5.0, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: EquinomixColors.emerald.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4.0),
                          border: Border.all(
                            color: EquinomixColors.emerald,
                            width: 0.8,
                          ),
                        ),
                        child: const Text(
                          "UNESCO LAB",
                          style: TextStyle(
                            fontFamily: "Plus Jakarta Sans",
                            fontWeight: FontWeight.w800,
                            fontSize: 8.5,
                            letterSpacing: 0.8,
                            color: EquinomixColors.emerald,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10.0),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
            decoration: BoxDecoration(
              color: const Color(0xFF0F1826),
              borderRadius: BorderRadius.circular(8.0),
              border: Border.all(
                color: EquinomixColors.borderGlass,
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.verified_outlined,
                  size: 12.0,
                  color: EquinomixColors.cyan,
                ),
                SizedBox(width: 5.0),
                Flexible(
                  child: Text(
                    "UNESCO SUSTAINABILITY LAB",
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: "Plus Jakarta Sans",
                      fontWeight: FontWeight.w700,
                      fontSize: 8.5,
                      letterSpacing: 0.6,
                      color: EquinomixColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

