enum AuthRole {
  student,
  educator,
  analyst,
  admin;

  String get label {
    switch (this) {
      case AuthRole.student:
        return "Student Researcher";
      case AuthRole.educator:
        return "Academic Faculty";
      case AuthRole.analyst:
        return "Macro ESG Analyst";
      case AuthRole.admin:
        return "UNESCO System Director";
    }
  }

  String get clearanceBadge {
    switch (this) {
      case AuthRole.student:
        return "TIER 1 • SCHOLASTIC";
      case AuthRole.educator:
        return "TIER 2 • INSTRUCTIONAL";
      case AuthRole.analyst:
        return "TIER 3 • TELEMETRY AUDIT";
      case AuthRole.admin:
        return "TIER 4 • ROOT EXECUTIVE";
    }
  }
}

enum AuthProviderType {
  google,
  microsoftEducation,
  jwtCustom;

  String get displayName {
    switch (this) {
      case AuthProviderType.google:
        return "Google Workspace for Education (OIDC)";
      case AuthProviderType.microsoftEducation:
        return "Microsoft Entra ID 365 (Edu SSO)";
      case AuthProviderType.jwtCustom:
        return "Institutional Bearer JWT (RFC 7519)";
    }
  }

  String get issuer {
    switch (this) {
      case AuthProviderType.google:
        return "https://accounts.google.com";
      case AuthProviderType.microsoftEducation:
        return "https://login.microsoftonline.com/education/v2.0";
      case AuthProviderType.jwtCustom:
        return "https://iam.equinomix.unesco.org";
    }
  }
}

class AuthUser {
  final String id;
  final String displayName;
  final String email;
  final AuthRole role;
  final AuthProviderType provider;
  final String institution;
  final String studentOrStaffId;
  final String jwtToken;
  final DateTime issuedAt;
  final DateTime expiresAt;
  final Map<String, dynamic> claims;

  const AuthUser({
    required this.id,
    required this.displayName,
    required this.email,
    required this.role,
    required this.provider,
    required this.institution,
    required this.studentOrStaffId,
    required this.jwtToken,
    required this.issuedAt,
    required this.expiresAt,
    required this.claims,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  Duration get timeRemaining {
    final diff = expiresAt.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  String get remainingFormatted {
    final duration = timeRemaining;
    if (duration == Duration.zero) return "EXPIRED";
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    if (hours > 0) {
      return "${hours}h ${minutes}m";
    }
    return "${minutes}m ${seconds}s";
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "displayName": displayName,
        "email": email,
        "role": role.name,
        "provider": provider.name,
        "institution": institution,
        "studentOrStaffId": studentOrStaffId,
        "jwtToken": jwtToken,
        "issuedAt": issuedAt.toIso8601String(),
        "expiresAt": expiresAt.toIso8601String(),
        "claims": claims,
      };
}
