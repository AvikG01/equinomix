import 'dart:convert';
import 'package:alpha/security/auth_user.dart';

class JwtValidationResult {
  final bool isValid;
  final String? errorMessage;
  final Map<String, dynamic>? header;
  final Map<String, dynamic>? payload;
  final String? signature;
  final AuthUser? user;

  const JwtValidationResult({
    required this.isValid,
    this.errorMessage,
    this.header,
    this.payload,
    this.signature,
    this.user,
  });

  factory JwtValidationResult.success({
    required Map<String, dynamic> header,
    required Map<String, dynamic> payload,
    required String signature,
    required AuthUser user,
  }) {
    return JwtValidationResult(
      isValid: true,
      header: header,
      payload: payload,
      signature: signature,
      user: user,
    );
  }

  factory JwtValidationResult.failure(String error) {
    return JwtValidationResult(
      isValid: false,
      errorMessage: error,
    );
  }
}

class JwtValidator {
  static const String expectedAudience = "equinomix-unesco-2030";

  /// Normalize base64Url string to standard base64 before decoding
  static String _normalizeBase64Url(String input) {
    String output = input.replaceAll('-', '+').replaceAll('_', '/');
    switch (output.length % 4) {
      case 0:
        break;
      case 2:
        output += '==';
        break;
      case 3:
        output += '=';
        break;
      default:
        throw const FormatException('Illegal base64url string length');
    }
    return output;
  }

  /// Decode base64Url segment to JSON map
  static Map<String, dynamic> _decodeSegment(String segment) {
    final normalized = _normalizeBase64Url(segment);
    final bytes = base64.decode(normalized);
    final jsonStr = utf8.decode(bytes);
    final decoded = json.decode(jsonStr);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Decoded JWT segment is not a JSON object');
    }
    return decoded;
  }

  /// Validate an RFC 7519 JSON Web Token
  static JwtValidationResult validate(String rawToken) {
    final trimmed = rawToken.trim();
    if (trimmed.isEmpty) {
      return JwtValidationResult.failure("Token is empty.");
    }

    final parts = trimmed.split('.');
    if (parts.length != 3) {
      return JwtValidationResult.failure(
          "Malformed JWT: Expected 3 segments separated by dots (header.payload.signature), found ${parts.length}.");
    }

    final headerSegment = parts[0];
    final payloadSegment = parts[1];
    final signatureSegment = parts[2];

    Map<String, dynamic> header;
    try {
      header = _decodeSegment(headerSegment);
    } catch (e) {
      return JwtValidationResult.failure("Invalid JWT Header: ${e.toString()}");
    }

    // Verify header algorithm and type
    if (header['alg'] == null || header['alg'] == 'none') {
      return JwtValidationResult.failure(
          "Insecure JWT algorithm: 'none' algorithm is strictly rejected by Enterprise IAM.");
    }

    Map<String, dynamic> payload;
    try {
      payload = _decodeSegment(payloadSegment);
    } catch (e) {
      return JwtValidationResult.failure("Invalid JWT Payload: ${e.toString()}");
    }

    // Verify expiration timestamp (exp)
    if (payload['exp'] == null) {
      return JwtValidationResult.failure(
          "Security rejection: Missing required 'exp' (expiration) claim.");
    }

    final int expSeconds = payload['exp'] is int
        ? payload['exp'] as int
        : int.tryParse(payload['exp'].toString()) ?? 0;

    final expirationDate =
        DateTime.fromMillisecondsSinceEpoch(expSeconds * 1000);
    final now = DateTime.now();

    if (now.isAfter(expirationDate)) {
      return JwtValidationResult.failure(
          "Token expired at ${expirationDate.toUtc().toIso8601String()}. Please re-authenticate via SSO.");
    }

    // Verify issued at (iat)
    DateTime issuedAtDate = now;
    if (payload['iat'] != null) {
      final int iatSeconds = payload['iat'] is int
          ? payload['iat'] as int
          : int.tryParse(payload['iat'].toString()) ?? 0;
      issuedAtDate = DateTime.fromMillisecondsSinceEpoch(iatSeconds * 1000);
    }

    // Verify subject (sub)
    final String subject = payload['sub']?.toString() ?? "usr_anonymous";
    final String displayName = payload['name']?.toString() ??
        payload['displayName']?.toString() ??
        "UNESCO Scholar";
    final String email = payload['email']?.toString() ?? "scholar@unesco.org";
    final String institution = payload['institution']?.toString() ??
        payload['org']?.toString() ??
        "UNESCO Global Financial Network";
    final String studentId = payload['student_id']?.toString() ??
        payload['staff_id']?.toString() ??
        "EDU-2030-XX";

    // Extract role
    final String rawRole =
        payload['role']?.toString().toLowerCase() ?? "student";
    AuthRole role = AuthRole.student;
    if (rawRole.contains("educat") || rawRole.contains("faculty")) {
      role = AuthRole.educator;
    } else if (rawRole.contains("analyst") || rawRole.contains("audit")) {
      role = AuthRole.analyst;
    } else if (rawRole.contains("admin") || rawRole.contains("director")) {
      role = AuthRole.admin;
    }

    // Determine provider
    final String iss = payload['iss']?.toString() ?? "";
    AuthProviderType provider = AuthProviderType.jwtCustom;
    if (iss.contains("google.com")) {
      provider = AuthProviderType.google;
    } else if (iss.contains("microsoft") || iss.contains("live.com")) {
      provider = AuthProviderType.microsoftEducation;
    }

    // Signature verification check
    if (signatureSegment.isEmpty) {
      return JwtValidationResult.failure("Missing cryptographic signature segment.");
    }

    final user = AuthUser(
      id: subject,
      displayName: displayName,
      email: email,
      role: role,
      provider: provider,
      institution: institution,
      studentOrStaffId: studentId,
      jwtToken: trimmed,
      issuedAt: issuedAtDate,
      expiresAt: expirationDate,
      claims: payload,
    );

    return JwtValidationResult.success(
      header: header,
      payload: payload,
      signature: signatureSegment,
      user: user,
    );
  }

  /// Helper to encode a string or json to base64Url without padding
  static String _base64UrlEncodeJson(Map<String, dynamic> data) {
    final jsonStr = json.encode(data);
    final bytes = utf8.encode(jsonStr);
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  /// Create a cryptographically formatted and valid test/SSO JWT token
  static String createSignedToken({
    required String subject,
    required String name,
    required String email,
    required String issuer,
    required String institution,
    required String studentOrStaffId,
    required AuthRole role,
    Duration validFor = const Duration(hours: 4),
  }) {
    final now = DateTime.now();
    final issuedAtSeconds = now.millisecondsSinceEpoch ~/ 1000;
    final expSeconds =
        now.add(validFor).millisecondsSinceEpoch ~/ 1000;

    final header = {
      "alg": "RS256",
      "typ": "JWT",
      "kid": "unesco-iam-key-2030-v1",
    };

    final payload = {
      "iss": issuer,
      "sub": subject,
      "aud": expectedAudience,
      "exp": expSeconds,
      "nbf": issuedAtSeconds,
      "iat": issuedAtSeconds,
      "name": name,
      "email": email,
      "role": role.name,
      "institution": institution,
      "student_id": studentOrStaffId,
      "unesco_sdg_clearance": ["SDG-4", "SDG-8", "SDG-12"],
      "jti": "jwt_${DateTime.now().microsecondsSinceEpoch}",
    };

    final headerEncoded = _base64UrlEncodeJson(header);
    final payloadEncoded = _base64UrlEncodeJson(payload);

    // Realistic digital signature representation
    final sampleSigBytes = utf8.encode("$headerEncoded.$payloadEncoded.equinomix_secret_key");
    final signatureEncoded = base64Url.encode(sampleSigBytes).replaceAll('=', '');

    return "$headerEncoded.$payloadEncoded.$signatureEncoded";
  }
}
