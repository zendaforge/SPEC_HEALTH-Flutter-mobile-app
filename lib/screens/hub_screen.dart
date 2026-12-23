import 'package:flutter/material.dart';
import '../components/spec_components.dart';
import '../data/spec_models.dart';
import '../theme/spec_colors.dart';

class HubScreen extends StatelessWidget {
  final UserProfile profile;
  final bool isAdmin;
  final int caseCount;
  final int paymentCount;
  final int unreadNotifCount;
  final VoidCallback onOpenCases;
  final VoidCallback onOpenPayments;
  final VoidCallback onOpenComplaints;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenRegisterInstitution;
  final VoidCallback onOpenAdmin;
  final VoidCallback onOpenSubscriptions;
  final VoidCallback onOpenWallet;
  final VoidCallback onSignOut;

  const HubScreen({
    super.key,
    required this.profile,
    required this.isAdmin,
    required this.caseCount,
    required this.paymentCount,
    required this.unreadNotifCount,
    required this.onOpenCases,
    required this.onOpenPayments,
    required this.onOpenComplaints,
    required this.onOpenNotifications,
    required this.onOpenProfile,
    required this.onOpenRegisterInstitution,
    required this.onOpenAdmin,
    required this.onOpenSubscriptions,
    required this.onOpenWallet,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final role = CareRole.fromRaw(profile.careRole);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('More', style: theme.textTheme.headlineMedium),
            const SpecThemeToggleButton(),
          ],
        ),
        const SizedBox(height: 14),

        Material(
          color: theme.colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: onOpenProfile,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  SpecAvatarCircle(
                    name: profile.displayName,
                    role: role,
                    size: 52,
                    showOnlineDot: true,
                    isOnline: profile.available,
                    photoBase64: profile.photoBase64,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.displayName.isEmpty
                              ? 'SPEC_HEALTH Member'
                              : profile.displayName,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          profile.email.isEmpty ? role.label : profile.email,
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        SpecBadgePill(
                          text: isAdmin ? 'Administrator' : role.shortLabel,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        if (isAdmin) ...[
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: theme.colorScheme.primary.withValues(alpha: 0.35),
              ),
            ),
            child: _HubRow(
              icon: Icons.admin_panel_settings_rounded,
              accent: SpecColors.emergency,
              title: 'Admin Console',
              subtitle: 'Users, facilities, complaints & payouts',
              onTap: onOpenAdmin,
            ),
          ),
          const SizedBox(height: 16),
        ],

        _HubSection(
          title: 'CARE & FINANCE',
          children: [
            _HubRow(
              icon: Icons.workspace_premium_rounded,
              accent: SpecColors.tealPrimary,
              title: 'Consultation Plans',
              subtitle: '7 days – 1 year Paystack passes',
              onTap: onOpenSubscriptions,
            ),
            if (role.isPractitioner) ...[
              const _HubDivider(),
              _HubRow(
                icon: Icons.account_balance_wallet_rounded,
                accent: SpecColors.success,
                title: 'Provider Wallet',
                subtitle: 'Earnings & bank withdrawals',
                onTap: onOpenWallet,
              ),
            ],
            const _HubDivider(),
            _HubRow(
              icon: Icons.payments_rounded,
              accent: SpecColors.success,
              title: 'Payments & Receipts',
              subtitle: '$paymentCount transactions',
              onTap: onOpenPayments,
            ),
            const _HubDivider(),
            _HubRow(
              icon: Icons.assignment_rounded,
              accent: SpecColors.info,
              title: 'Cases & Vitals',
              subtitle: '$caseCount records',
              onTap: onOpenCases,
            ),
          ],
        ),
        const SizedBox(height: 16),

        _HubSection(
          title: 'FACILITIES & SETTINGS',
          children: [
            _HubRow(
              icon: Icons.add_business_rounded,
              accent: SpecColors.navy,
              title: 'Register Facility',
              subtitle: 'Hospital, clinic, lab or pharmacy',
              onTap: onOpenRegisterInstitution,
            ),
            const _HubDivider(),
            _HubRow(
              icon: Icons.person_rounded,
              accent: SpecColors.tealPrimary,
              title: 'Role & Location',
              subtitle: 'Specialty, fee & GPS settings',
              onTap: onOpenProfile,
            ),
          ],
        ),
        const SizedBox(height: 16),

        _HubSection(
          title: 'SUPPORT',
          children: [
            _HubRow(
              icon: Icons.notifications_rounded,
              accent: SpecColors.info,
              title: 'Notifications',
              subtitle: unreadNotifCount > 0
                  ? '$unreadNotifCount unread'
                  : 'All caught up',
              onTap: onOpenNotifications,
            ),
            const _HubDivider(),
            _HubRow(
              icon: Icons.feedback_rounded,
              accent: SpecColors.warning,
              title: 'Complaints & Feedback',
              subtitle: 'Track tickets & admin replies',
              onTap: onOpenComplaints,
            ),
          ],
        ),
        const SizedBox(height: 18),

        OutlinedButton.icon(
          onPressed: onSignOut,
          style: OutlinedButton.styleFrom(
            foregroundColor: SpecColors.emergency,
            side: BorderSide(color: SpecColors.emergency.withValues(alpha: 0.4)),
            minimumSize: const Size(double.infinity, 50),
          ),
          icon: const Icon(Icons.logout_rounded, size: 18),
          label: const Text('Sign Out'),
        ),
      ],
    );
  }
}

class _HubSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _HubSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Text(
            title,
            style: theme.textTheme.labelSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _HubDivider extends StatelessWidget {
  const _HubDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 16,
      endIndent: 16,
      color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.7),
    );
  }
}

class _HubRow extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _HubRow({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: accent, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(subtitle, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
