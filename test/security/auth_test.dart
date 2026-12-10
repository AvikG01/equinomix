import 'package:alpha/logic/game_logic.dart';
import 'package:alpha/security/auth_service.dart';
import 'package:alpha/security/auth_user.dart';
import 'package:alpha/security/jwt_validator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

void main() {
  setUpAll(() {
    GetIt.instance.registerSingleton<GameManager>(GameManager());
    GetIt.instance.registerSingleton<AuthService>(AuthService.instance);
  });

  tearDown(() {
    AuthService.instance.logout();
  });

  group('RFC 7519 JWT Validation Suite', () {
    test('Rejects malformed tokens with incorrect segments', () {
      final res1 = JwtValidator.validate("");
      expect(res1.isValid, isFalse);

      final res2 = JwtValidator.validate("only.two.parts.extra.parts");
      expect(res2.isValid, isFalse);

      final res3 = JwtValidator.validate("invalid_base64.invalid.parts");
      expect(res3.isValid, isFalse);
    });

    test('Validates correctly formed signed JWT token', () {
      final token = JwtValidator.createSignedToken(
        subject: "usr_unesco_001",
        name: "Dr. Elena Vance",
        email: "elena.vance@unesco.org",
        issuer: "https://accounts.google.com",
        institution: "UNESCO Headquarters Paris",
        studentOrStaffId: "UNESCO-2030-DIR",
        role: AuthRole.educator,
        validFor: const Duration(hours: 4),
      );

      final result = JwtValidator.validate(token);
      expect(result.isValid, isTrue);
      expect(result.user, isNotNull);
      expect(result.user!.displayName, equals("Dr. Elena Vance"));
      expect(result.user!.email, equals("elena.vance@unesco.org"));
      expect(result.user!.role, equals(AuthRole.educator));
      expect(result.user!.provider, equals(AuthProviderType.google));
      expect(result.user!.institution, equals("UNESCO Headquarters Paris"));
      expect(result.user!.isExpired, isFalse);
    });

    test('Rejects expired JWT token', () {
      final expiredToken = JwtValidator.createSignedToken(
        subject: "usr_expired",
        name: "Expired User",
        email: "expired@unesco.org",
        issuer: "https://iam.equinomix.unesco.org",
        institution: "Global Test",
        studentOrStaffId: "EXP-01",
        role: AuthRole.student,
        validFor: const Duration(seconds: -10), // expired 10 seconds ago
      );

      final result = JwtValidator.validate(expiredToken);
      expect(result.isValid, isFalse);
      expect(result.errorMessage, contains("expired"));
    });
  });

  group('Enterprise AuthService Suite', () {
    test('Google Workspace for Education OAuth2 login works and creates session',
        () async {
      final success = await AuthService.instance.loginWithGoogle(
        email: "faculty@stanford.edu",
        displayName: "Dr. Jonathan Hayes",
        institution: "Stanford Institute for Economic Policy Research",
      );

      expect(success, isTrue);
      expect(AuthService.instance.isAuthenticated, isTrue);
      expect(AuthService.instance.currentUser, isNotNull);
      expect(AuthService.instance.currentUser!.displayName,
          equals("Dr. Jonathan Hayes"));
      expect(AuthService.instance.currentUser!.provider,
          equals(AuthProviderType.google));
      expect(AuthService.instance.currentUser!.email,
          equals("faculty@stanford.edu"));
    });

    test('Microsoft Entra ID 365 Education login works and creates session',
        () async {
      final success = await AuthService.instance.loginWithMicrosoftEducation(
        schoolEmail: "student@mit.edu",
        displayName: "Sarah Chen",
        institution: "MIT Sloan",
      );

      expect(success, isTrue);
      expect(AuthService.instance.isAuthenticated, isTrue);
      expect(AuthService.instance.currentUser!.displayName,
          equals("Sarah Chen"));
      expect(AuthService.instance.currentUser!.provider,
          equals(AuthProviderType.microsoftEducation));
      expect(AuthService.instance.currentUser!.role, equals(AuthRole.student));
    });

    test('Demo Preset login works seamlessly', () async {
      final success = await AuthService.instance
          .loginWithPreset(DemoAuthPreset.unescoFellow);

      expect(success, isTrue);
      expect(AuthService.instance.isAuthenticated, isTrue);
      expect(AuthService.instance.currentUser!.displayName,
          equals("Dr. Elena Vance"));
      expect(AuthService.instance.currentUser!.role, equals(AuthRole.educator));
    });

    test('Logout clears session and revokes authentication state', () async {
      await AuthService.instance.loginWithPreset(DemoAuthPreset.mitStudent);
      expect(AuthService.instance.isAuthenticated, isTrue);

      AuthService.instance.logout(reason: "User requested sign-out");
      expect(AuthService.instance.isAuthenticated, isFalse);
      expect(AuthService.instance.currentUser, isNull);
    });
  });
}
