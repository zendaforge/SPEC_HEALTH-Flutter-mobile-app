import 'package:flutter/material.dart';
import '../components/spec_components.dart';
import '../data/spec_models.dart';
import '../theme/spec_colors.dart';

class HomeDashboardScreen extends StatelessWidget {
  final UserProfile profile;
  final String currentUserId;
  final bool isAdmin;
  final List<DirectoryEntry> directory;
  final List<Institution> institutions;
  final List<Consultation> consultations;
  final List<EmergencyAlert> activeEmergencies;
  final List<PaymentRecord> payments;
  final int unreadNotifCount;
  final void Function(bool) onToggleAvailability;
  final VoidCallback onAutoMatch;
  final VoidCallback onOpenDiscover;
  final VoidCallback onOpenEmergency;
  final VoidCallback onOpenRegisterInstitution;
  final VoidCallback onOpenPayments;
  final VoidCallback onOpenCases;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenSubscriptions;
  final VoidCallback onOpenWallet;
  final VoidCallback onOpenAdmin;
  final void Function(DirectoryEntry) onStartChatWithPeer;
  final void Function(DirectoryEntry, bool isVideo) onStartCallWithPeer;

  const HomeDashboardScreen({
    super.key,
    required this.profile,
    required this.currentUserId,
    required this.isAdmin,
    required this.directory,
    required this.institutions,
    required this.consultations,
    required this.activeEmergencies,
    required this.payments,
    required this.unreadNotifCount,
    required this.onToggleAvailability,
    required this.onAutoMatch,
    required this.onOpenDiscover,
    required this.onOpenEmergency,
    required this.onOpenRegisterInstitution,
    required this.onOpenPayments,
    required this.onOpenCases,
    required this.onOpenNotifications,
    required this.onOpenProfile,
    required this.onOpenSubscriptions,
    required this.onOpenWallet,
    required this.onOpenAdmin,
    required this.onStartChatWithPeer,
    required this.onStartCallWithPeer,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final role = CareRole.fromRaw(profile.careRole);
    final nearby = directory
        .where((e) =>
            e.userId != currentUserId &&
            CareRole.fromRaw(e.careRole).isPractitioner)
        .toList()
      ..sort((a, b) {
        final da = haversineKm(profile.latitude, profile.longitude, a.latitude, a.longitude) ?? 99999;
        final db = haversineKm(profile.latitude, profile.longitude, b.latitude, b.longitude) ?? 99999;
        return da.compareTo(db);
      });
    final topNearby = nearby.take(6).toList();
    final totalVolume = payments
        .where((p) => p.status == 'PAID')
        .fold<int>(0, (sum, p) => sum + p.amountNgn);
    final daysLeft = subscriptionDaysLeft(profile);

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      children: [
        // Header row
        Row(
          children: [
            GestureDetector(
              onTap: onOpenProfile,
              child: SpecAvatarCircle(
                name: profile.displayName,
                role: role,
                size: 48,
                showOnlineDot: true,
                isOnline: profile.available,
                photoBase64: profile.photoBase64,
              ),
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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      SpecBadgePill(
                        text: isAdmin ? 'Admin' : role.shortLabel,
                        containerColor: roleAccentColor(role).withValues(alpha: 0.14),
                        contentColor: roleAccentColor(role),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          profile.city.isEmpty ? 'Set city' : profile.city,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SpecThemeToggleButton(),
            IconButton(
              onPressed: onOpenNotifications,
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.notifications_rounded),
                  if (unreadNotifCount > 0)
                    Positioned(
                      right: -1,
                      top: -1,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: SpecColors.emergency,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (['DECLINED', 'SUSPENDED', 'REMOVED'].contains(profile.approvalStatus)) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: SpecColors.emergency.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: SpecColors.emergency.withValues(alpha: 0.4),
              ),
            ),
            child: Text(
              'Account ${profile.approvalStatus.toLowerCase()}. Update your profile or contact support.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: SpecColors.emergency,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],

        if (isAdmin) ...[
          Material(
            color: theme.colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: theme.colorScheme.primary.withValues(alpha: 0.35),
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: onOpenAdmin,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.admin_panel_settings_rounded,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Admin Control Center',
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            'Users, facilities, complaints & payouts',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SpecBadgePill(text: 'Open'),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],

        SpecEmergencyBanner(
          onOpenEmergency: onOpenEmergency,
          onDialEmergency: () => openSystemDialer('112'),
          activeCount: activeEmergencies.length,
        ),
        const SizedBox(height: 14),

        if (role.isPractitioner) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.available
                            ? 'Online • Visible Nearby'
                            : 'Offline • Hidden from Auto-Match',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: profile.available
                              ? SpecColors.success
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        '${role.label} • Fee: ${formatNgn(profile.consultationFeeNgn)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: profile.available,
                  onChanged: onToggleAvailability,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Auto-Match Hero Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [SpecColors.navyDeep, SpecColors.navy, SpecColors.tealPrimary],
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SpecBadgePill(
                      text: 'LIVE NEARBY MATCH',
                      containerColor: SpecColors.tealBright.withValues(alpha: 0.22),
                      contentColor: SpecColors.tealBright,
                      icon: Icons.location_on_rounded,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Find Care Nearby',
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      role.isPractitioner || isSubscriptionActive(profile)
                          ? 'Chat, voice & video consults ready.'
                          : 'Subscribe to consult verified clinicians.',
                      style: const TextStyle(
                        color: Color(0xFFCDE5E8),
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: onAutoMatch,
                      style: FilledButton.styleFrom(
                        backgroundColor: SpecColors.tealBright,
                        foregroundColor: SpecColors.navyDeep,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                      label: const Text('Auto-Match Now'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.asset(
                  'assets/images/img_spec_consult.jpg',
                  width: 98,
                  height: 98,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // KPI Grid
        Row(
          children: [
            Expanded(
              child: SpecMetricTile(
                title: 'Practitioners',
                value: '${nearby.length}',
                subtitle: 'Available nearby',
                icon: Icons.medical_services_rounded,
                accent: SpecColors.tealPrimary,
                onTap: onOpenDiscover,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SpecMetricTile(
                title: 'Hospitals & Labs',
                value: '${institutions.length}',
                subtitle: 'Registered facilities',
                icon: Icons.local_hospital_rounded,
                accent: SpecColors.navy,
                onTap: onOpenDiscover,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: SpecMetricTile(
                title: 'Consultations',
                value: '${consultations.length}',
                subtitle: 'Active chat & calls',
                icon: Icons.forum_rounded,
                accent: SpecColors.info,
                onTap: onOpenDiscover,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SpecMetricTile(
                title: 'Payments',
                value: formatNgn(totalVolume, zeroAsFree: false),
                subtitle: '${payments.length} receipts',
                icon: Icons.payments_rounded,
                accent: SpecColors.success,
                onTap: onOpenPayments,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Quick Actions
        const SpecSectionHeader('Quick Actions'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _QuickActionTile(
                icon: role.isPractitioner
                    ? Icons.account_balance_wallet_rounded
                    : Icons.workspace_premium_rounded,
                label: role.isPractitioner
                    ? 'Wallet'
                    : (daysLeft > 0 ? '${daysLeft}d Pass' : 'Plans'),
                accent: role.isPractitioner
                    ? SpecColors.success
                    : SpecColors.tealPrimary,
                onTap: role.isPractitioner ? onOpenWallet : onOpenSubscriptions,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionTile(
                icon: Icons.add_business_rounded,
                label: 'Facility',
                accent: SpecColors.navy,
                onTap: onOpenRegisterInstitution,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionTile(
                icon: Icons.payments_rounded,
                label: 'Payments',
                accent: SpecColors.success,
                onTap: onOpenPayments,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionTile(
                icon: Icons.assignment_rounded,
                label: 'Cases',
                accent: SpecColors.warning,
                onTap: onOpenCases,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Medical Specialties
        SpecSectionHeader(
          'Medical Specialties',
          actionLabel: 'Browse all',
          onAction: onOpenDiscover,
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: CareRole.practitionerFilters.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, idx) {
              final r = CareRole.practitionerFilters[idx];
              final accent = roleAccentColor(r);
              return Material(
                color: theme.colorScheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: onOpenDiscover,
                  child: SizedBox(
                    width: 86,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(roleIcon(r), color: accent, size: 22),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          r.shortLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 18),

        // Nearby Practitioners
        SpecSectionHeader(
          'Nearby Practitioners',
          actionLabel: 'View all',
          onAction: onOpenDiscover,
        ),
        const SizedBox(height: 10),
        if (topNearby.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: const Text('No practitioners online right now.'),
          )
        else
          SizedBox(
            height: 176,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: topNearby.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, idx) {
                final entry = topNearby[idx];
                final pRole = CareRole.fromRaw(entry.careRole);
                final dist = haversineKm(
                  profile.latitude,
                  profile.longitude,
                  entry.latitude,
                  entry.longitude,
                );
                return Container(
                  width: 248,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SpecAvatarCircle(
                            name: entry.displayName,
                            role: pRole,
                            showOnlineDot: true,
                            isOnline: entry.available,
                            photoBase64: entry.photoBase64,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  entry.specialty.isEmpty
                                      ? pRole.label
                                      : entry.specialty,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        children: [
                          SpecDistanceChip(formatDistance(dist)),
                          SpecBadgePill(
                            text: formatNgn(entry.consultationFeeNgn),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: _MiniPeerAction(
                              icon: Icons.forum_rounded,
                              bg: theme.colorScheme.primaryContainer,
                              fg: theme.colorScheme.primary,
                              onTap: () => onStartChatWithPeer(entry),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MiniPeerAction(
                              icon: Icons.call_rounded,
                              bg: theme.colorScheme.secondaryContainer,
                              fg: theme.colorScheme.onSecondaryContainer,
                              onTap: () => onStartCallWithPeer(entry, false),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MiniPeerAction(
                              icon: Icons.video_call_rounded,
                              bg: theme.colorScheme.primary,
                              fg: Colors.white,
                              onTap: () => onStartCallWithPeer(entry, true),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        const SizedBox(height: 18),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: SizedBox(
          height: 88,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: accent, size: 18),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniPeerAction extends StatelessWidget {
  final IconData icon;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  const _MiniPeerAction({
    required this.icon,
    required this.bg,
    required this.fg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Icon(icon, color: fg, size: 18),
        ),
      ),
    );
  }
}
