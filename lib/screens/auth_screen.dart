import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth/spec_auth_service.dart';
import '../components/spec_components.dart';
import '../data/spec_models.dart';
import '../theme/spec_colors.dart';

class AuthScreen extends StatefulWidget {
  final void Function(bool requestedAdminPortal) onAuthSuccess;
  const AuthScreen({super.key, required this.onAuthSuccess});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _signingIn = false;
  bool _adminAttempt = false;
  String? _error;

  Future<void> _handleGoogleSignIn({required bool forAdmin}) async {
    final auth = context.read<SpecAuthService>();
    setState(() {
      _error = null;
      _signingIn = true;
      _adminAttempt = forAdmin;
    });
    final err = await auth.signInWithGoogle(forAdminPortal: forAdmin);
    if (!mounted) return;
    setState(() => _signingIn = false);
    if (err == null) {
      widget.onAuthSuccess(forAdmin);
    } else if (err.isNotEmpty) {
      setState(() => _error = err);
    }
  }

  Future<void> _quickEnter(CareRole role, {required bool openAdmin}) async {
    final auth = context.read<SpecAuthService>();
    setState(() {
      _error = null;
      _signingIn = true;
      _adminAttempt = openAdmin;
    });
    final uid = role == CareRole.admin
        ? 'local_admin_01'
        : role.isPractitioner
            ? 'local_doctor_01'
            : 'local_patient_01';
    final name = role == CareRole.admin
        ? 'SPEC_HEALTH Admin'
        : role.isPractitioner
            ? 'Dr. Samuel Okafor'
            : 'Ada Patient';
    final email = role == CareRole.admin
        ? 'zendaforge@gmail.com'
        : role.isPractitioner
            ? 'doctor@spechealth.app'
            : 'patient@spechealth.app';
    await auth.signInWithLocalProfile(
      uid: uid,
      displayName: name,
      email: email,
      role: role,
    );
    if (!mounted) return;
    setState(() => _signingIn = false);
    widget.onAuthSuccess(openAdmin);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<SpecAuthService>();

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              SpecColors.navyDeep,
              SpecColors.navy,
              SpecColors.navyElevated,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Flexible(
                          child: SpecBrandMark(
                            darkBackground: true,
                            subtitle: 'Connected Care',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Material(
                          color: SpecColors.emergency.withValues(alpha: 0.22),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                            side: BorderSide(
                              color: const Color(0xFFF87171).withValues(alpha: 0.55),
                            ),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: () => openSystemDialer('112'),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.call_rounded,
                                    color: Color(0xFFFFD6DA),
                                    size: 16,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'SOS 112',
                                    style: TextStyle(
                                      color: Color(0xFFFFD6DA),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Hero card
                    Container(
                      height: 260,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        color: SpecColors.navyDeep,
                        border: Border.all(
                          color: SpecColors.tealBright.withValues(alpha: 0.24),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            'assets/images/img_spec_hero.jpg',
                            fit: BoxFit.cover,
                          ),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  SpecColors.navyDeep.withValues(alpha: 0.30),
                                  SpecColors.navyDeep.withValues(alpha: 0.90),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 16,
                            left: 16,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: SpecColors.navyDeep.withValues(alpha: 0.72),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: SpecColors.tealBright.withValues(alpha: 0.42),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: SpecColors.tealGlow,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Text(
                                    'LIVE 24/7 CARE',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            left: 20,
                            right: 20,
                            bottom: 20,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Clinical Care, Right Around You',
                                  style: theme.textTheme.headlineMedium?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Verified clinicians, hospitals & labs near you.',
                                  style: TextStyle(
                                    color: Color(0xFFD5ECEF),
                                    fontSize: 13.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Feature pills
                    const Row(
                      children: [
                        Expanded(
                          child: _AuthMiniFeature(Icons.location_on_rounded, 'Nearby'),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: _AuthMiniFeature(Icons.video_call_rounded, 'Calls'),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: _AuthMiniFeature(Icons.local_hospital_rounded, 'Facilities'),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: _AuthMiniFeature(Icons.payments_rounded, 'Payments'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    if (_error != null) ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: SpecColors.emergency.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: SpecColors.emergency.withValues(alpha: 0.55),
                          ),
                        ),
                        child: Text(
                          _error!,
                          style: const TextStyle(
                            color: Color(0xFFFFD6DA),
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Primary Google Sign-In
                    SizedBox(
                      height: 56,
                      child: FilledButton.icon(
                        onPressed: _signingIn
                            ? null
                            : () => _handleGoogleSignIn(forAdmin: false),
                        style: FilledButton.styleFrom(
                          backgroundColor: SpecColors.tealBright,
                          foregroundColor: SpecColors.navyDeep,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        icon: _signingIn && !_adminAttempt
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: SpecColors.navyDeep,
                                ),
                              )
                            : const Icon(Icons.account_circle_rounded, size: 22),
                        label: const Text(
                          'Sign in with Google',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Quick Test / Seamless Standalone Access
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.bolt_rounded,
                                color: SpecColors.tealBright,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  auth.firebaseReady
                                      ? 'Or Quick Demo Access'
                                      : 'Quick Access (Offline / Test Mode Ready)',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _QuickRoleButton(
                                  label: 'Patient',
                                  icon: Icons.person_rounded,
                                  onTap: _signingIn
                                      ? null
                                      : () => _quickEnter(
                                            CareRole.patient,
                                            openAdmin: false,
                                          ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _QuickRoleButton(
                                  label: 'Doctor',
                                  icon: Icons.medical_services_rounded,
                                  onTap: _signingIn
                                      ? null
                                      : () => _quickEnter(
                                            CareRole.doctor,
                                            openAdmin: false,
                                          ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _QuickRoleButton(
                                  label: 'Admin',
                                  icon: Icons.admin_panel_settings_rounded,
                                  onTap: _signingIn
                                      ? null
                                      : () => _quickEnter(
                                            CareRole.admin,
                                            openAdmin: true,
                                          ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Admin Console Card
                    Material(
                      color: Colors.white.withValues(alpha: 0.08),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: _signingIn
                            ? null
                            : () => _handleGoogleSignIn(forAdmin: true),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: SpecColors.tealBright.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: _signingIn && _adminAttempt
                                    ? const Padding(
                                        padding: EdgeInsets.all(10),
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: SpecColors.tealBright,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.admin_panel_settings_rounded,
                                        color: SpecColors.tealBright,
                                        size: 22,
                                      ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Admin Console',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    Text(
                                      'Authorized sign-in with Google',
                                      style: TextStyle(
                                        color: Color(0xFFB4CFDA),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                color: SpecColors.tealBright,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shield_rounded,
                          color: SpecColors.tealBright,
                          size: 14,
                        ),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'AES-256 Encrypted • Android & iOS',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Color(0xFF9FBECB),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthMiniFeature extends StatelessWidget {
  final IconData icon;
  final String label;
  const _AuthMiniFeature(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        children: [
          Icon(icon, color: SpecColors.tealBright, size: 18),
          const SizedBox(height: 5),
          Text(
            label,
            maxLines: 1,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickRoleButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  const _QuickRoleButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SpecColors.tealPrimary.withValues(alpha: 0.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: SpecColors.tealBright.withValues(alpha: 0.4)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          child: Column(
            children: [
              Icon(icon, color: SpecColors.tealBright, size: 18),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
