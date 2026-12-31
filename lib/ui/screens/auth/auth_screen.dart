import 'dart:convert';
import 'package:alpha/logic/data/player.dart';
import 'package:alpha/security/auth_service.dart';
import 'package:alpha/security/auth_user.dart';
import 'package:alpha/security/jwt_validator.dart';
import 'package:alpha/services.dart';
import 'package:alpha/styles.dart';
import 'package:alpha/ui/common/alpha_button.dart';
import 'package:alpha/ui/common/alpha_container.dart';
import 'package:alpha/ui/common/alpha_scaffold.dart';
import 'package:alpha/ui/screens/dashboard/dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Controllers for SSO custom entry
  final TextEditingController _ssoEmailController =
      TextEditingController(text: "scholar@university.edu");
  final TextEditingController _ssoNameController =
      TextEditingController(text: "Prof. Jordan Miller");
  final TextEditingController _ssoInstitutionController =
      TextEditingController(text: "Oxford Institute for Global Economy");

  // Controller for custom JWT
  final TextEditingController _jwtTokenController = TextEditingController();

  String? _jwtPreviewError;
  Map<String, dynamic>? _previewHeader;
  Map<String, dynamic>? _previewPayload;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    // Populate a sample valid JWT in the custom JWT box for instant demonstration
    _jwtTokenController.text = JwtValidator.createSignedToken(
      subject: "usr_unesco_scholar_2030",
      name: "Dr. Kenji Sato",
      email: "kenji.sato@tokyo-u.ac.jp",
      issuer: "https://iam.equinomix.unesco.org",
      institution: "University of Tokyo & UNESCO Asia-Pacific",
      studentOrStaffId: "UTOKYO-FIN-2030",
      role: AuthRole.educator,
      validFor: const Duration(hours: 6),
    );

    _parseJwtPreview(_jwtTokenController.text);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _ssoEmailController.dispose();
    _ssoNameController.dispose();
    _ssoInstitutionController.dispose();
    _jwtTokenController.dispose();
    super.dispose();
  }

  void _parseJwtPreview(String text) {
    setState(() {
      try {
        final parts = text.trim().split('.');
        if (parts.length == 3) {
          final headerNorm = _normalize(parts[0]);
          final payloadNorm = _normalize(parts[1]);
          _previewHeader =
              json.decode(utf8.decode(base64.decode(headerNorm)));
          _previewPayload =
              json.decode(utf8.decode(base64.decode(payloadNorm)));
          _jwtPreviewError = null;
        } else {
          _jwtPreviewError = "Token must have 3 segments separated by dots.";
          _previewHeader = null;
          _previewPayload = null;
        }
      } catch (e) {
        _jwtPreviewError = "Error parsing JWT: ${e.toString()}";
        _previewHeader = null;
        _previewPayload = null;
      }
    });
  }

  String _normalize(String input) {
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
        break;
    }
    return output;
  }

  Future<void> _handleGoogleSso() async {
    final success = await AuthService.instance.loginWithGoogle(
      email: _ssoEmailController.text.trim(),
      displayName: _ssoNameController.text.trim(),
      institution: _ssoInstitutionController.text.trim(),
    );
    if (success && mounted) {
      _showSuccessSnackbar("Authenticated with Google Workspace for Education");
    }
  }

  Future<void> _handleMicrosoftSso() async {
    final success = await AuthService.instance.loginWithMicrosoftEducation(
      schoolEmail: _ssoEmailController.text.trim(),
      displayName: _ssoNameController.text.trim(),
      institution: _ssoInstitutionController.text.trim(),
    );
    if (success && mounted) {
      _showSuccessSnackbar("Authenticated with Microsoft Entra ID 365 Education");
    }
  }

  Future<void> _handleJwtLogin() async {
    final token = _jwtTokenController.text.trim();
    final success = await AuthService.instance.loginWithJwt(token);
    if (success && mounted) {
      _showSuccessSnackbar("JWT Token Verified & Authenticated");
    }
  }

  Future<void> _handlePresetLogin(DemoAuthPreset preset) async {
    final success = await AuthService.instance.loginWithPreset(preset);
    if (success && mounted) {
      _showSuccessSnackbar("Logged in as ${preset.personaName} (${preset.institution})");
    }
  }

  void _showSuccessSnackbar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "🛡️ $msg",
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: EquinomixColors.emerald,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showClaimsModal(BuildContext context, AuthUser user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: EquinomixColors.bgDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: EquinomixColors.cyan, width: 1.5),
        ),
        title: Row(
          children: [
            const Icon(Icons.token_rounded, color: EquinomixColors.cyan),
            const SizedBox(width: 10),
            const Text(
              "RFC 7519 Claims Inspector",
              style: TextStyle(
                fontFamily: "LexendMega",
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 580,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: EquinomixColors.emerald.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: EquinomixColors.emerald.withOpacity(0.4),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.verified_user_rounded,
                          color: EquinomixColors.emerald, size: 20),
                      SizedBox(width: 8),
                      Text(
                        "CRYPTOGRAPHIC SIGNATURE: VALID (RS256 / SHA-256)",
                        style: TextStyle(
                          fontFamily: "JetBrains Mono",
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: EquinomixColors.emerald,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  "DECODED CLAIMS PAYLOAD (JSON):",
                  style: TextStyle(
                    fontFamily: "JetBrains Mono",
                    fontSize: 11,
                    color: EquinomixColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: EquinomixColors.borderGlass),
                  ),
                  child: SelectableText(
                    const JsonEncoder.withIndent('  ').convert(user.claims),
                    style: const TextStyle(
                      fontFamily: "JetBrains Mono",
                      fontSize: 12,
                      color: EquinomixColors.cyan,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  "RAW BEARER TOKEN:",
                  style: TextStyle(
                    fontFamily: "JetBrains Mono",
                    fontSize: 11,
                    color: EquinomixColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SelectableText(
                    user.jwtToken,
                    style: const TextStyle(
                      fontFamily: "JetBrains Mono",
                      fontSize: 10,
                      color: EquinomixColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close Inspector",
                style: TextStyle(color: EquinomixColors.cyan)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthService.instance,
      builder: (context, _) {
        final auth = AuthService.instance;
        final currentUser = auth.currentUser;

        return AlphaScaffold(
          title: "ENTERPRISE IDENTITY & ACCESS",
          onTapBack: () => Navigator.of(context).pop(),
          children: [
            const SizedBox(height: 16),

            // Top Status Hero
            Container(
              constraints: const BoxConstraints(maxWidth: 960),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: EquinomixColors.bgSurfaceGlass,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: auth.isAuthenticated
                      ? EquinomixColors.emerald.withOpacity(0.6)
                      : EquinomixColors.borderGlass,
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: auth.isAuthenticated
                        ? const Color(0x2200F59B)
                        : Colors.black26,
                    blurRadius: 20,
                  )
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: auth.isAuthenticated
                          ? EquinomixColors.emerald.withOpacity(0.15)
                          : EquinomixColors.coral.withOpacity(0.15),
                      border: Border.all(
                        color: auth.isAuthenticated
                            ? EquinomixColors.emerald
                            : EquinomixColors.coral,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      auth.isAuthenticated
                          ? Icons.shield_rounded
                          : Icons.shield_outlined,
                      color: auth.isAuthenticated
                          ? EquinomixColors.emerald
                          : EquinomixColors.coral,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: (auth.isAuthenticated
                                        ? EquinomixColors.emerald
                                        : EquinomixColors.coral)
                                    .withOpacity(0.15),
                              ),
                              child: Text(
                                auth.isAuthenticated
                                    ? "ACTIVE SESSION • OIDC VERIFIED"
                                    : "UNAUTHENTICATED • ZERO TRUST",
                                style: TextStyle(
                                  fontFamily: "JetBrains Mono",
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: auth.isAuthenticated
                                      ? EquinomixColors.emerald
                                      : EquinomixColors.coral,
                                ),
                              ),
                            ),
                            if (auth.isAuthenticated) ...[
                              const SizedBox(width: 10),
                              Text(
                                "TTL: ${currentUser?.remainingFormatted}",
                                style: const TextStyle(
                                  fontFamily: "JetBrains Mono",
                                  fontSize: 11,
                                  color: EquinomixColors.textSecondary,
                                ),
                              ),
                            ]
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          auth.isAuthenticated
                              ? "${currentUser!.displayName} (${currentUser.role.label})"
                              : "Guest Session — Authentication Required for Financial Engine",
                          style: const TextStyle(
                            fontFamily: "LexendMega",
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        if (auth.isAuthenticated)
                          Text(
                            "${currentUser!.institution} • ID: ${currentUser.studentOrStaffId} • ${currentUser.email}",
                            style: const TextStyle(
                              fontFamily: "Plus Jakarta Sans",
                              fontSize: 13,
                              color: EquinomixColors.cyan,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (auth.isAuthenticated) ...[
                    IconButton(
                      icon: const Icon(Icons.info_outline_rounded,
                          color: EquinomixColors.cyan),
                      tooltip: "Inspect JWT Claims",
                      onPressed: () => _showClaimsModal(context, currentUser!),
                    ),
                    const SizedBox(width: 8),
                    AlphaButton(
                      width: 145,
                      height: 44,
                      title: "Log Out",
                      color: EquinomixColors.coral,
                      icon: Icons.logout_rounded,
                      onTap: () => auth.logout(),
                    ),
                  ]
                ],
              ),
            ),

            if (auth.errorMessage != null) ...[
              const SizedBox(height: 16),
              Container(
                constraints: const BoxConstraints(maxWidth: 960),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: EquinomixColors.coral.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: EquinomixColors.coral.withOpacity(0.5)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline,
                        color: EquinomixColors.coral),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        auth.errorMessage!,
                        style: const TextStyle(
                          fontFamily: "Plus Jakarta Sans",
                          color: EquinomixColors.coral,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Tab Bar
            Container(
              constraints: const BoxConstraints(maxWidth: 960),
              decoration: BoxDecoration(
                color: EquinomixColors.bgDark,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: EquinomixColors.borderGlass),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorColor: EquinomixColors.cyan,
                labelColor: EquinomixColors.cyan,
                unselectedLabelColor: EquinomixColors.textSecondary,
                tabs: const [
                  Tab(
                    icon: Icon(Icons.corporate_fare_rounded, size: 20),
                    text: "Institutional SSO (Google & MS 365)",
                  ),
                  Tab(
                    icon: Icon(Icons.badge_rounded, size: 20),
                    text: "Fast Institutional Personas",
                  ),
                  Tab(
                    icon: Icon(Icons.vpn_key_rounded, size: 20),
                    text: "RFC 7519 JWT Bearer Inspector",
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Tab View Body
            Container(
              constraints: const BoxConstraints(maxWidth: 960),
              height: 380,
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Tab 1: Enterprise SSO
                  _buildEnterpriseSsoTab(auth),

                  // Tab 2: Fast Personas
                  _buildFastPersonasTab(auth),

                  // Tab 3: Custom JWT Bearer
                  _buildJwtInspectorTab(auth),
                ],
              ),
            ),

            const SizedBox(height: 14),

            if (auth.isAuthenticated)
              AlphaButton(
                width: 360,
                height: 54,
                title: "Launch Simulation Dashboard",
                color: EquinomixColors.emerald,
                icon: Icons.rocket_launch_rounded,
                onTap: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                        builder: (context) => DashboardScreen()),
                    (route) => false,
                  );
                },
              ),

            const SizedBox(height: 20),
          ],
        );
      },
    );
  }

  Widget _buildEnterpriseSsoTab(AuthService auth) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "SINGLE SIGN-ON / OPENID CONNECT DIRECTORY",
            style: TextStyle(
              fontFamily: "LexendMega",
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: EquinomixColors.cyan,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            "Connect your verified university or United Nations institutional account via OAuth2/OIDC discovery.",
            style: TextStyle(
              fontFamily: "Plus Jakarta Sans",
              fontSize: 13,
              color: EquinomixColors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),

          // Inputs
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  label: "Academic / Institutional Email",
                  controller: _ssoEmailController,
                  icon: Icons.email_outlined,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildTextField(
                  label: "Scholar / Faculty Full Name",
                  controller: _ssoNameController,
                  icon: Icons.person_outline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildTextField(
            label: "Home University / Research Institute",
            controller: _ssoInstitutionController,
            icon: Icons.account_balance_outlined,
          ),
          const SizedBox(height: 24),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: _SsoProviderButton(
                  title: "Sign in with Google Workspace",
                  subtitle: "Google OpenID Connect (accounts.google.com)",
                  icon: Icons.g_mobiledata_rounded,
                  color: EquinomixColors.cyan,
                  isLoading: auth.isLoading,
                  onTap: _handleGoogleSso,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _SsoProviderButton(
                  title: "Sign in with Microsoft 365",
                  subtitle: "Entra ID for Education (login.microsoftonline.com)",
                  icon: Icons.window_rounded,
                  color: EquinomixColors.emerald,
                  isLoading: auth.isLoading,
                  onTap: _handleMicrosoftSso,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFastPersonasTab(AuthService auth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "INSTITUTIONAL BENCHMARK PERSONAS",
          style: TextStyle(
            fontFamily: "LexendMega",
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: EquinomixColors.cyan,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          "Instant one-click pre-verified credential profiles for evaluation and demonstration.",
          style: TextStyle(
            fontFamily: "Plus Jakarta Sans",
            fontSize: 13,
            color: EquinomixColors.textSecondary,
          ),
        ),
        const SizedBox(height: 20),

        Expanded(
          child: ListView(
            children: [
              _PersonaCard(
                preset: DemoAuthPreset.mitStudent,
                badge: "TIER 1 • STUDENT FELLOW",
                badgeColor: EquinomixColors.cyan,
                description:
                    "Pursues quantitative algorithmic portfolio modeling & Micro-Venture innovation at MIT Sloan.",
                onSelect: () => _handlePresetLogin(DemoAuthPreset.mitStudent),
              ),
              const SizedBox(height: 12),
              _PersonaCard(
                preset: DemoAuthPreset.unescoFellow,
                badge: "TIER 2 • FACULTY LEAD",
                badgeColor: EquinomixColors.emerald,
                description:
                    "Senior Education Director focusing on SDG 4 (Education) & SDG 8 (Decent Work) policy frameworks.",
                onSelect: () => _handlePresetLogin(DemoAuthPreset.unescoFellow),
              ),
              const SizedBox(height: 12),
              _PersonaCard(
                preset: DemoAuthPreset.esgAnalyst,
                badge: "TIER 3 • ESG AUDITOR",
                badgeColor: EquinomixColors.gold,
                description:
                    "Audits corporate governance, environmental impact ratings, and United Nations SDG 12 compliance.",
                onSelect: () => _handlePresetLogin(DemoAuthPreset.esgAnalyst),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildJwtInspectorTab(AuthService auth) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "RAW BEARER JWT INPUT & CLAIM PARSER",
                style: TextStyle(
                  fontFamily: "LexendMega",
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: EquinomixColors.cyan,
                ),
              ),
              Text(
                _jwtPreviewError == null ? "VALID FORMAT (3 SEGMENTS)" : "MALFORMED",
                style: TextStyle(
                  fontFamily: "JetBrains Mono",
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: _jwtPreviewError == null
                      ? EquinomixColors.emerald
                      : EquinomixColors.coral,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _jwtTokenController,
            maxLines: 4,
            style: const TextStyle(
              fontFamily: "JetBrains Mono",
              fontSize: 12,
              color: Colors.white,
            ),
            decoration: InputDecoration(
              hintText: "Paste your JWT bearer token (header.payload.signature)...",
              hintStyle: const TextStyle(color: EquinomixColors.textMuted),
              filled: true,
              fillColor: EquinomixColors.bgDark,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: EquinomixColors.borderGlass),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: EquinomixColors.cyan),
              ),
            ),
            onChanged: _parseJwtPreview,
          ),
          const SizedBox(height: 16),

          if (_previewPayload != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black45,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: EquinomixColors.borderGlass),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "PARSED CLAIMS PREVIEW:",
                    style: TextStyle(
                      fontFamily: "JetBrains Mono",
                      fontSize: 11,
                      color: EquinomixColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Sub: ${_previewPayload!['sub']} | Role: ${_previewPayload!['role']} | Exp: ${_previewPayload!['exp']}",
                    style: const TextStyle(
                      fontFamily: "JetBrains Mono",
                      fontSize: 12,
                      color: EquinomixColors.cyan,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          AlphaButton(
            width: double.infinity,
            height: 48,
            title: "Validate & Authenticate Token",
            color: EquinomixColors.cyan,
            icon: Icons.check_circle_outline,
            disabled: auth.isLoading,
            onTap: _handleJwtLogin,
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontFamily: "Plus Jakarta Sans",
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: EquinomixColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          style: const TextStyle(
            fontFamily: "Plus Jakarta Sans",
            color: Colors.white,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: EquinomixColors.cyan, size: 20),
            filled: true,
            fillColor: EquinomixColors.bgDark,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: EquinomixColors.borderGlass),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: EquinomixColors.cyan),
            ),
          ),
        ),
      ],
    );
  }
}

class _SsoProviderButton extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool isLoading;
  final VoidCallback onTap;

  const _SsoProviderButton({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isLoading ? null : onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: EquinomixColors.bgDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.5), width: 1.5),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.12), blurRadius: 16),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.15),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: "Plus Jakarta Sans",
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: "JetBrains Mono",
                      fontSize: 10,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: color, size: 16),
          ],
        ),
      ),
    );
  }
}

class _PersonaCard extends StatelessWidget {
  final DemoAuthPreset preset;
  final String badge;
  final Color badgeColor;
  final String description;
  final VoidCallback onSelect;

  const _PersonaCard({
    required this.preset,
    required this.badge,
    required this.badgeColor,
    required this.description,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: EquinomixColors.bgDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: EquinomixColors.borderGlass),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: badgeColor.withOpacity(0.2),
            child: Text(
              preset.personaName.substring(0, 1),
              style: TextStyle(
                fontFamily: "LexendMega",
                color: badgeColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      preset.personaName,
                      style: const TextStyle(
                        fontFamily: "Plus Jakarta Sans",
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: badgeColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        badge,
                        style: TextStyle(
                          fontFamily: "JetBrains Mono",
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: badgeColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  "${preset.institution} • ${preset.email}",
                  style: const TextStyle(
                    fontFamily: "JetBrains Mono",
                    fontSize: 11,
                    color: EquinomixColors.cyan,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontFamily: "Plus Jakarta Sans",
                    fontSize: 12,
                    color: EquinomixColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          AlphaButton(
            width: 145,
            height: 42,
            title: "Authorize",
            color: badgeColor,
            onTap: onSelect,
          ),
        ],
      ),
    );
  }
}
