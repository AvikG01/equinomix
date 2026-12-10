import 'dart:async';
import 'package:alpha/logic/data/careers.dart';
import 'package:alpha/logic/data/player.dart';
import 'package:alpha/security/auth_user.dart';
import 'package:alpha/security/jwt_validator.dart';
import 'package:alpha/services.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

enum DemoAuthPreset {
  mitStudent,
  unescoFellow,
  esgAnalyst;

  String get personaName {
    switch (this) {
      case DemoAuthPreset.mitStudent:
        return "Alex Rivera";
      case DemoAuthPreset.unescoFellow:
        return "Dr. Elena Vance";
      case DemoAuthPreset.esgAnalyst:
        return "Amara Okafor";
    }
  }

  String get email {
    switch (this) {
      case DemoAuthPreset.mitStudent:
        return "alex.rivera@mit.edu";
      case DemoAuthPreset.unescoFellow:
        return "elena.vance@unesco.org";
      case DemoAuthPreset.esgAnalyst:
        return "amara.okafor@worldbank.org";
    }
  }

  String get institution {
    switch (this) {
      case DemoAuthPreset.mitStudent:
        return "MIT Sloan School of Management";
      case DemoAuthPreset.unescoFellow:
        return "UNESCO Institute for Lifelong Learning";
      case DemoAuthPreset.esgAnalyst:
        return "Global Sustainable Finance Institute";
    }
  }

  String get idNumber {
    switch (this) {
      case DemoAuthPreset.mitStudent:
        return "MIT-2030-9184";
      case DemoAuthPreset.unescoFellow:
        return "UNESCO-DIR-0428";
      case DemoAuthPreset.esgAnalyst:
        return "GSF-ANALYST-582";
    }
  }

  AuthRole get role {
    switch (this) {
      case DemoAuthPreset.mitStudent:
        return AuthRole.student;
      case DemoAuthPreset.unescoFellow:
        return AuthRole.educator;
      case DemoAuthPreset.esgAnalyst:
        return AuthRole.analyst;
    }
  }

  AuthProviderType get provider {
    switch (this) {
      case DemoAuthPreset.mitStudent:
        return AuthProviderType.microsoftEducation;
      case DemoAuthPreset.unescoFellow:
        return AuthProviderType.google;
      case DemoAuthPreset.esgAnalyst:
        return AuthProviderType.jwtCustom;
    }
  }
}

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  static AuthService get instance => _instance;

  final Logger _log = Logger("AuthService");

  AuthUser? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  Timer? _sessionExpiryChecker;

  AuthService._internal();

  // Getters
  AuthUser? get currentUser => _currentUser;
  bool get isAuthenticated =>
      _currentUser != null && !_currentUser!.isExpired;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _startExpiryMonitoring() {
    _sessionExpiryChecker?.cancel();
    _sessionExpiryChecker =
        Timer.periodic(const Duration(seconds: 15), (timer) {
      if (_currentUser != null && _currentUser!.isExpired) {
        _log.warning("Session token has expired for user ${_currentUser!.email}");
        logout(reason: "Session token expired. Please re-authenticate via SSO.");
      }
    });
  }

  /// Sign In with Google Workspace for Education (OAuth2 / OIDC)
  Future<bool> loginWithGoogle({
    String? email,
    String? displayName,
    String? institution,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // Simulate realistic async network handshakes with Google OIDC identity provider
    await Future.delayed(const Duration(milliseconds: 650));

    final effectiveEmail = email ?? "elena.vance@unesco.org";
    final effectiveName = displayName ?? "Dr. Elena Vance";
    final effectiveInst =
        institution ?? "UNESCO Institute for Lifelong Learning";

    final token = JwtValidator.createSignedToken(
      subject: "google_oidc_${effectiveEmail.hashCode.abs()}",
      name: effectiveName,
      email: effectiveEmail,
      issuer: "https://accounts.google.com",
      institution: effectiveInst,
      studentOrStaffId: "GOOG-EDU-${DateTime.now().millisecondsSinceEpoch % 10000}",
      role: AuthRole.educator,
      validFor: const Duration(hours: 8),
    );

    return _processToken(token);
  }

  /// Sign In with Microsoft Entra ID / 365 Education SSO
  Future<bool> loginWithMicrosoftEducation({
    String? schoolEmail,
    String? displayName,
    String? institution,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // Simulate realistic OAuth2 / SAML / OIDC handshake with Microsoft
    await Future.delayed(const Duration(milliseconds: 700));

    final effectiveEmail = schoolEmail ?? "alex.rivera@mit.edu";
    final effectiveName = displayName ?? "Alex Rivera";
    final effectiveInst =
        institution ?? "MIT Sloan School of Management";

    final token = JwtValidator.createSignedToken(
      subject: "ms_entra_${effectiveEmail.hashCode.abs()}",
      name: effectiveName,
      email: effectiveEmail,
      issuer: "https://login.microsoftonline.com/education/v2.0",
      institution: effectiveInst,
      studentOrStaffId: "MS-EDU-${DateTime.now().millisecondsSinceEpoch % 10000}",
      role: AuthRole.student,
      validFor: const Duration(hours: 6),
    );

    return _processToken(token);
  }

  /// Sign In using custom Institutional JWT Bearer Token
  Future<bool> loginWithJwt(String jwtToken) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 300));
    return _processToken(jwtToken);
  }

  /// Quick 1-click SSO Authentication using Institutional Profiles
  Future<bool> loginWithPreset(DemoAuthPreset preset) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 400));

    final token = JwtValidator.createSignedToken(
      subject: "inst_sub_${preset.name}",
      name: preset.personaName,
      email: preset.email,
      issuer: preset.provider.issuer,
      institution: preset.institution,
      studentOrStaffId: preset.idNumber,
      role: preset.role,
      validFor: const Duration(hours: 12),
    );

    return _processToken(token);
  }

  bool _processToken(String token) {
    final result = JwtValidator.validate(token);
    _isLoading = false;

    if (!result.isValid || result.user == null) {
      _errorMessage = result.errorMessage ?? "Invalid JWT token validation failure.";
      _currentUser = null;
      _log.warning("Authentication failed: $_errorMessage");
      notifyListeners();
      return false;
    }

    _currentUser = result.user;
    _errorMessage = null;
    _startExpiryMonitoring();
    _log.info(
        "Successfully authenticated user: ${_currentUser!.displayName} (${_currentUser!.email}) via ${_currentUser!.provider.displayName}");

    // Automatically synchronize player profile to ensure backend engine compatibility
    _syncPlayerSession(_currentUser!);

    notifyListeners();
    return true;
  }

  /// Seamlessly synchronizes player state without modifying engine code
  void _syncPlayerSession(AuthUser user) {
    try {
      if (playerManager.getPlayerCount() == 0) {
        playerManager.createPlayer(
          user.displayName,
          PlayerAvatar.avatar1,
          PlayerColor.blue,
          PlayerGoals.career,
          Job.marketingAssistant,
        );
        gameManager.startGame();
        _log.info("Provisioned player session for ${user.displayName}");
      }
    } catch (e) {
      _log.warning("Non-critical player sync notice: $e");
    }
  }

  /// Sign out and revoke active JWT session
  void logout({String? reason}) {
    _sessionExpiryChecker?.cancel();
    _sessionExpiryChecker = null;
    _currentUser = null;
    _errorMessage = reason;
    _isLoading = false;
    _log.info("User logged out. Reason: ${reason ?? 'User initiated'}");
    notifyListeners();
  }

  @override
  void dispose() {
    _sessionExpiryChecker?.cancel();
    super.dispose();
  }
}
