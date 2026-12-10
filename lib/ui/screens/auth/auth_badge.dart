import 'package:alpha/security/auth_service.dart';
import 'package:alpha/styles.dart';
import 'package:alpha/ui/screens/auth/auth_screen.dart';
import 'package:flutter/material.dart';

class AuthSessionBadge extends StatelessWidget {
  const AuthSessionBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthService.instance,
      builder: (context, _) {
        final auth = AuthService.instance;
        final user = auth.currentUser;

        if (!auth.isAuthenticated || user == null) {
          return GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const AuthScreen()),
              );
            },
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
              decoration: BoxDecoration(
                color: EquinomixColors.coral.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(
                  color: EquinomixColors.coral.withOpacity(0.4),
                  width: 1.0,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7.0,
                    height: 7.0,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: EquinomixColors.coral,
                      boxShadow: [
                        BoxShadow(
                          color: EquinomixColors.coral,
                          blurRadius: 4.0,
                        )
                      ],
                    ),
                  ),
                  const SizedBox(width: 6.0),
                  const Text(
                    "GUEST / IAM UNVERIFIED",
                    style: TextStyle(
                      fontFamily: "JetBrains Mono",
                      fontSize: 10.0,
                      fontWeight: FontWeight.w700,
                      color: EquinomixColors.coral,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(width: 6.0),
                  const Icon(
                    Icons.lock_outline_rounded,
                    size: 13.0,
                    color: EquinomixColors.coral,
                  ),
                ],
              ),
            ),
          );
        }

        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const AuthScreen()),
            );
          },
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12.0, vertical: 5.0),
            decoration: BoxDecoration(
              color: EquinomixColors.bgDark,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(
                color: EquinomixColors.cyan.withOpacity(0.4),
                width: 1.0,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x2200E5FF),
                  blurRadius: 8.0,
                )
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7.0,
                  height: 7.0,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: EquinomixColors.emerald,
                    boxShadow: [
                      BoxShadow(
                        color: EquinomixColors.emerald,
                        blurRadius: 5.0,
                      )
                    ],
                  ),
                ),
                const SizedBox(width: 8.0),
                Text(
                  user.displayName,
                  style: const TextStyle(
                    fontFamily: "Plus Jakarta Sans",
                    fontSize: 11.0,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 6.0),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                  decoration: BoxDecoration(
                    color: EquinomixColors.cyan.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(4.0),
                  ),
                  child: Text(
                    user.role.name.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: "JetBrains Mono",
                      fontSize: 9.0,
                      fontWeight: FontWeight.w800,
                      color: EquinomixColors.cyan,
                    ),
                  ),
                ),
                const SizedBox(width: 6.0),
                Text(
                  "⏱️ ${user.remainingFormatted}",
                  style: const TextStyle(
                    fontFamily: "JetBrains Mono",
                    fontSize: 10.0,
                    color: EquinomixColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
