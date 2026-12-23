import 'package:flutter/material.dart';
import '../components/spec_components.dart';
import '../data/media_attachment_helper.dart';
import '../data/spec_models.dart';
import '../theme/spec_colors.dart';
import '../theme/spec_theme.dart';
import 'admin_console_dialogs.dart';

class _ManagedUserRow {
  final String userId;
  final String displayName;
  final String email;
  final String careRole;
  final String specialty;
  final String city;
  final String licenseNumber;
  final String licenceStatus;
  final String approvalStatus;
  final String? photoBase64;

  const _ManagedUserRow({
    required this.userId,
    required this.displayName,
    required this.email,
    required this.careRole,
    required this.specialty,
    required this.city,
    required this.licenseNumber,
    required this.licenceStatus,
    required this.approvalStatus,
    required this.photoBase64,
  });
}

class AdminConsoleScreen extends StatefulWidget {
  final bool isAdmin;
  final String adminEmail;
  final List<DirectoryEntry> directory;
  final List<Institution> institutions;
  final List<EmergencyAlert> activeEmergencies;
  final List<UserProfile> allUsers;
  final List<WithdrawalRequest> allWithdrawals;
  final List<VerificationDoc> allDocs;
  final List<PaymentRecord> allPayments;
  final List<SubscriptionRecord> allSubscriptions;
  final List<ComplaintTicket> allComplaints;
  final List<EmergencyAlert> allEmergencies;
  final List<Consultation> allConsultations;
  final VoidCallback onStartAdminStreams;
  final void Function(String userId, String approvalStatus, String licenceStatus)
      onUpdateUserStatus;
  final void Function(String userId, {bool deleteProfile}) onRemoveUser;
  final void Function(String institutionId, String status) onVerifyInstitution;
  final void Function(String institutionId) onDeleteInstitution;
  final void Function(String docId, String status) onReviewDoc;
  final void Function(WithdrawalRequest, WithdrawalStatus, String)
      onProcessWithdrawal;
  final void Function(ComplaintTicket, ComplaintStatus, String)
      onRespondComplaint;
  final void Function(String alertId, EmergencyStatus status)
      onUpdateEmergencyStatus;
  final void Function(String message) onNotify;

  const AdminConsoleScreen({
    super.key,
    required this.isAdmin,
    required this.adminEmail,
    required this.directory,
    required this.institutions,
    required this.activeEmergencies,
    required this.allUsers,
    required this.allWithdrawals,
    required this.allDocs,
    required this.allPayments,
    required this.allSubscriptions,
    required this.allComplaints,
    required this.allEmergencies,
    required this.allConsultations,
    required this.onStartAdminStreams,
    required this.onUpdateUserStatus,
    required this.onRemoveUser,
    required this.onVerifyInstitution,
    required this.onDeleteInstitution,
    required this.onReviewDoc,
    required this.onProcessWithdrawal,
    required this.onRespondComplaint,
    required this.onUpdateEmergencyStatus,
    required this.onNotify,
  });

  @override
  State<AdminConsoleScreen> createState() => _AdminConsoleScreenState();
}

class _AdminConsoleScreenState extends State<AdminConsoleScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  String _userQuery = '';
  String _userFilter = 'ALL';
  String _complaintFilter = 'OPEN';
  String _payoutFilter = 'ALL';

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 6, vsync: this);
    if (widget.isAdmin) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => widget.onStartAdminStreams());
    }
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  List<_ManagedUserRow> _mergedUsers() {
    final dirById = {for (final d in widget.directory) d.userId: d};
    final userById = {
      for (final u in widget.allUsers)
        (u.userId.isEmpty ? u.id : u.userId): u,
    };
    final ids = {...userById.keys, ...dirById.keys}
        .where((e) => e.isNotEmpty)
        .toList();
    final rows = ids.map((uid) {
      final u = userById[uid];
      final d = dirById[uid];
      return _ManagedUserRow(
        userId: uid,
        displayName: (u?.displayName.isNotEmpty == true)
            ? u!.displayName
            : (d?.displayName.isNotEmpty == true ? d!.displayName : 'Member'),
        email: u?.email ?? '',
        careRole: (u?.careRole.isNotEmpty == true)
            ? u!.careRole
            : (d?.careRole ?? ''),
        specialty: (u?.specialty.isNotEmpty == true)
            ? u!.specialty
            : (d?.specialty ?? ''),
        city: (u?.city.isNotEmpty == true) ? u!.city : (d?.city ?? ''),
        licenseNumber: (u?.licenseNumber.isNotEmpty == true)
            ? u!.licenseNumber
            : (d?.licenseNumber ?? ''),
        licenceStatus: (d?.licenceStatus.isNotEmpty == true)
            ? d!.licenceStatus
            : (u?.licenceStatus ?? ''),
        approvalStatus: (u?.approvalStatus.isNotEmpty == true)
            ? u!.approvalStatus
            : (d?.approvalStatus.isNotEmpty == true
                ? d!.approvalStatus
                : 'APPROVED'),
        photoBase64: u?.photoBase64 ?? d?.photoBase64,
      );
    }).toList();
    rows.sort((a, b) {
      final ap = (a.licenceStatus == 'PENDING' || a.approvalStatus == 'PENDING')
          ? 0
          : 1;
      final bp = (b.licenceStatus == 'PENDING' || b.approvalStatus == 'PENDING')
          ? 0
          : 1;
      if (ap != bp) return ap.compareTo(bp);
      return a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase());
    });
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (!widget.isAdmin) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.admin_panel_settings_rounded,
                  size: 52, color: theme.colorScheme.primary),
              const SizedBox(height: 12),
              Text('Admin Access Only',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(
                'Sign in with an authorized administrator account to access this console.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      );
    }

    final merged = _mergedUsers();
    final openComplaints = widget.allComplaints.where((c) {
      final st = ComplaintStatus.fromRaw(c.status);
      return st != ComplaintStatus.resolved && st != ComplaintStatus.closed;
    }).toList();
    final pendingPayouts = widget.allWithdrawals
        .where((w) => w.status == WithdrawalStatus.pending.wireName)
        .toList();
    final pendingUsers = merged
        .where((u) =>
            u.licenceStatus == 'PENDING' || u.approvalStatus == 'PENDING')
        .length;
    final liveEmergencies = (widget.allEmergencies.isEmpty
            ? widget.activeEmergencies
            : widget.allEmergencies)
        .where((e) =>
            e.status == EmergencyStatus.active.wireName ||
            e.status == EmergencyStatus.responding.wireName)
        .toList();
    final totalRevenue = widget.allPayments
        .where((p) => p.status == 'PAID')
        .fold<int>(0, (s, p) => s + p.amountNgn);

    return Column(
      children: [
        // Live banner
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [SpecColors.navyDeep, SpecColors.navy, SpecColors.tealPrimary],
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: SpecColors.tealBright.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.admin_panel_settings_rounded,
                  color: SpecColors.tealBright,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Control Center',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      widget.adminEmail.isEmpty
                          ? 'Authorized Administrator'
                          : widget.adminEmail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFCAE3E8),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: SpecColors.success.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: SpecColors.tealBright,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      'LIVE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            const Tab(text: 'Overview'),
            Tab(text: pendingUsers > 0 ? 'Users ($pendingUsers)' : 'Users'),
            const Tab(text: 'Facilities'),
            Tab(
              text: openComplaints.isNotEmpty
                  ? 'Complaints (${openComplaints.length})'
                  : 'Complaints',
            ),
            Tab(
              text: pendingPayouts.isNotEmpty
                  ? 'Payouts (${pendingPayouts.length})'
                  : 'Payouts',
            ),
            const Tab(text: 'Activity'),
          ],
        ),

        Expanded(
          child: TabBarView(
            controller: _tabCtrl,
            children: [
              // Overview
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: SpecMetricTile(
                          title: 'Users',
                          value: '${merged.length}',
                          subtitle: '$pendingUsers pending',
                          icon: Icons.groups_rounded,
                          accent: SpecColors.tealPrimary,
                          onTap: () => _tabCtrl.animateTo(1),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SpecMetricTile(
                          title: 'Facilities',
                          value: '${widget.institutions.length}',
                          subtitle:
                              '${widget.institutions.where((i) => i.verificationStatus == "VERIFIED").length} verified',
                          icon: Icons.local_hospital_rounded,
                          accent: SpecColors.navy,
                          onTap: () => _tabCtrl.animateTo(2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: SpecMetricTile(
                          title: 'Complaints',
                          value: '${openComplaints.length}',
                          subtitle: '${widget.allComplaints.length} total',
                          icon: Icons.feedback_rounded,
                          accent: SpecColors.warning,
                          onTap: () => _tabCtrl.animateTo(3),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SpecMetricTile(
                          title: 'Payouts',
                          value: '${pendingPayouts.length}',
                          subtitle: 'Pending review',
                          icon: Icons.account_balance_wallet_rounded,
                          accent: SpecColors.info,
                          onTap: () => _tabCtrl.animateTo(4),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: SpecMetricTile(
                          title: 'Revenue',
                          value: formatNgn(totalRevenue, zeroAsFree: false),
                          subtitle: '${widget.allSubscriptions.length} plans',
                          icon: Icons.payments_rounded,
                          accent: SpecColors.success,
                          onTap: () => _tabCtrl.animateTo(5),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SpecMetricTile(
                          title: 'Consults',
                          value: '${widget.allConsultations.length}',
                          subtitle: '${liveEmergencies.length} live SOS',
                          icon: Icons.forum_rounded,
                          accent: liveEmergencies.isNotEmpty
                              ? SpecColors.emergency
                              : SpecColors.tealPrimary,
                          onTap: () => _tabCtrl.animateTo(5),
                        ),
                      ),
                    ],
                  ),
                  if (liveEmergencies.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    SpecSectionHeader(
                      'Live SOS Alerts (${liveEmergencies.length})',
                    ),
                    const SizedBox(height: 10),
                    ...liveEmergencies.map((alert) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: SpecColors.emergency.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.emergency_rounded,
                                  color: SpecColors.emergency),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(alert.requesterName,
                                        style: theme.textTheme.titleSmall),
                                    Text(
                                      alert.description,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              OutlinedButton(
                                onPressed: () => widget.onUpdateEmergencyStatus(
                                  alert.id,
                                  EmergencyStatus.resolved,
                                ),
                                child: const Text('Resolve'),
                              ),
                            ],
                          ),
                        )),
                  ],
                ],
              ),

              // Users
              _buildUsersTab(theme, merged),

              // Facilities
              _buildFacilitiesTab(theme),

              // Complaints
              _buildComplaintsTab(theme, openComplaints.length),

              // Payouts
              _buildPayoutsTab(theme),

              // Activity
              _buildActivityTab(theme),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUsersTab(ThemeData theme, List<_ManagedUserRow> merged) {
    final q = _userQuery.trim().toLowerCase();
    final filtered = merged.where((u) {
      final role = CareRole.fromRaw(u.careRole);
      final matchFilter = switch (_userFilter) {
        'PENDING' =>
          u.licenceStatus == 'PENDING' || u.approvalStatus == 'PENDING',
        'APPROVED' =>
          u.approvalStatus == 'APPROVED' && u.licenceStatus != 'PENDING',
        'DECLINED' => u.approvalStatus == 'DECLINED',
        'SUSPENDED' =>
          u.approvalStatus == 'SUSPENDED' || u.approvalStatus == 'REMOVED',
        'PATIENTS' => role == CareRole.patient,
        _ => true,
      };
      final matchQuery = q.isEmpty ||
          u.displayName.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q) ||
          u.specialty.toLowerCase().contains(q) ||
          u.city.toLowerCase().contains(q) ||
          role.label.toLowerCase().contains(q);
      return matchFilter && matchQuery;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          onChanged: (v) => setState(() => _userQuery = v),
          decoration: const InputDecoration(
            hintText: 'Search name, email, role or city…',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: const [
            ('ALL', 'All'),
            ('PENDING', 'Pending'),
            ('APPROVED', 'Approved'),
            ('DECLINED', 'Declined'),
            ('SUSPENDED', 'Suspended'),
            ('PATIENTS', 'Patients'),
          ]
              .map((p) => FilterChip(
                    selected: _userFilter == p.$1,
                    onSelected: (_) => setState(() => _userFilter = p.$1),
                    label: Text(p.$2),
                  ))
              .toList(),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          const SpecEmptyState(
            title: 'No matching users',
            message: 'Adjust the filter or search query.',
          )
        else
          ...filtered.map((entry) {
            final role = CareRole.fromRaw(entry.careRole);
            final docs =
                widget.allDocs.where((d) => d.userId == entry.userId).toList();
            final statusLabel = entry.approvalStatus == 'REMOVED'
                ? 'Removed'
                : entry.approvalStatus == 'DECLINED'
                    ? 'Declined'
                    : entry.approvalStatus == 'SUSPENDED'
                        ? 'Suspended'
                        : entry.licenceStatus == 'PENDING'
                            ? 'Pending'
                            : entry.licenceStatus == 'VERIFIED'
                                ? 'Verified'
                                : (entry.approvalStatus.isEmpty
                                    ? 'Approved'
                                    : entry.approvalStatus);
            final badgeColor = ['Verified', 'APPROVED', 'Approved']
                    .contains(statusLabel)
                ? SpecColors.success
                : ['Declined', 'Suspended', 'Removed'].contains(statusLabel)
                    ? SpecColors.emergency
                    : SpecColors.warning;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SpecAvatarCircle(
                        name: entry.displayName,
                        role: role,
                        size: 44,
                        photoBase64: entry.photoBase64,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(entry.displayName,
                                style: theme.textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700)),
                            Text(
                              '${role.shortLabel}${entry.specialty.isNotEmpty ? " • ${entry.specialty}" : entry.city.isNotEmpty ? " • ${entry.city}" : ""}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall,
                            ),
                            if (entry.email.isNotEmpty)
                              Text(entry.email,
                                  style: theme.textTheme.labelSmall),
                            if (entry.licenseNumber.isNotEmpty)
                              Text('License: ${entry.licenseNumber}',
                                  style: theme.textTheme.labelSmall
                                      ?.copyWith(fontFamily: specMonoFont)),
                          ],
                        ),
                      ),
                      SpecBadgePill(
                        text: statusLabel,
                        containerColor: badgeColor.withValues(alpha: 0.14),
                        contentColor: badgeColor,
                      ),
                    ],
                  ),
                  if (docs.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    ...docs.map((doc) => InkWell(
                          onTap: () async {
                            if (doc.base64Data.isEmpty) return;
                            try {
                              await MediaAttachmentHelper
                                  .openAttachmentInViewer(
                                fileName: doc.fileName,
                                mimeType: doc.mimeType,
                                base64Data: doc.base64Data,
                              );
                            } catch (_) {
                              widget.onNotify('No viewer app available.');
                            }
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 4),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.description_rounded,
                                    size: 16, color: SpecColors.info),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '${VerificationDocType.fromRaw(doc.docType).label}: ${doc.fileName} (${formatFileSize(doc.sizeBytes)})',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      widget.onReviewDoc(doc.id, 'APPROVED'),
                                  icon: const Icon(Icons.check_circle_rounded,
                                      color: SpecColors.success, size: 18),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      widget.onReviewDoc(doc.id, 'REJECTED'),
                                  icon: const Icon(Icons.close_rounded,
                                      color: SpecColors.emergency, size: 18),
                                ),
                              ],
                            ),
                          ),
                        )),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: SpecColors.success,
                          ),
                          onPressed: () => widget.onUpdateUserStatus(
                            entry.userId,
                            'APPROVED',
                            role.isPractitioner ? 'VERIFIED' : 'NOT_APPLICABLE',
                          ),
                          child: const Text('Approve'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => widget.onUpdateUserStatus(
                            entry.userId,
                            'DECLINED',
                            role.isPractitioner ? 'REJECTED' : 'NOT_APPLICABLE',
                          ),
                          child: const Text('Decline'),
                        ),
                      ),
                      IconButton(
                        onPressed: () => showAdminConfirmDialog(
                          context: context,
                          title: 'Remove ${entry.displayName}?',
                          message:
                              'This removes the user from the active directory and marks their account removed.',
                          confirmLabel: 'Remove',
                          onConfirm: () => widget.onRemoveUser(entry.userId),
                        ),
                        icon: const Icon(Icons.delete_rounded,
                            color: SpecColors.emergency),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  Widget _buildFacilitiesTab(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: widget.institutions.isEmpty
          ? const [
              SpecEmptyState(
                title: 'No facilities registered',
                message:
                    'Hospitals, clinics, labs, and pharmacies will appear here.',
              ),
            ]
          : widget.institutions.map((inst) {
              final badgeColor = inst.verificationStatus == 'VERIFIED'
                  ? SpecColors.success
                  : inst.verificationStatus == 'SUSPENDED'
                      ? SpecColors.emergency
                      : SpecColors.warning;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(inst.name,
                                  style: theme.textTheme.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700)),
                              Text(
                                '${InstitutionType.fromRaw(inst.institutionType).shortLabel} • ${inst.city} • ${inst.hotline}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        SpecBadgePill(
                          text: inst.verificationStatus,
                          containerColor: badgeColor.withValues(alpha: 0.14),
                          contentColor: badgeColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: SpecColors.success,
                            ),
                            onPressed: () =>
                                widget.onVerifyInstitution(inst.id, 'VERIFIED'),
                            child: const Text('Approve'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => widget.onVerifyInstitution(
                                inst.id, 'SUSPENDED'),
                            child: const Text('Suspend'),
                          ),
                        ),
                        IconButton(
                          onPressed: () => showAdminConfirmDialog(
                            context: context,
                            title: 'Remove ${inst.name}?',
                            message:
                                'This permanently deletes this facility listing from the directory.',
                            confirmLabel: 'Delete',
                            onConfirm: () =>
                                widget.onDeleteInstitution(inst.id),
                          ),
                          icon: const Icon(Icons.delete_rounded,
                              color: SpecColors.emergency),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
    );
  }

  Widget _buildComplaintsTab(ThemeData theme, int openCount) {
    final filtered = widget.allComplaints.where((c) {
      final st = ComplaintStatus.fromRaw(c.status);
      return switch (_complaintFilter) {
        'OPEN' =>
          st != ComplaintStatus.resolved && st != ComplaintStatus.closed,
        'RESOLVED' =>
          st == ComplaintStatus.resolved || st == ComplaintStatus.closed,
        _ => true,
      };
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 8,
          children: [
            ('ALL', 'All (${widget.allComplaints.length})'),
            ('OPEN', 'Open ($openCount)'),
            ('RESOLVED', 'Resolved'),
          ]
              .map((p) => FilterChip(
                    selected: _complaintFilter == p.$1,
                    onSelected: (_) => setState(() => _complaintFilter = p.$1),
                    label: Text(p.$2),
                  ))
              .toList(),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          const SpecEmptyState(
            title: 'All clear',
            message: 'No complaints in this view.',
          )
        else
          ...filtered.map((ticket) {
            final st = ComplaintStatus.fromRaw(ticket.status);
            final color = (st == ComplaintStatus.resolved ||
                    st == ComplaintStatus.closed)
                ? SpecColors.success
                : (st == ComplaintStatus.inProgress ||
                        st == ComplaintStatus.underReview)
                    ? SpecColors.info
                    : SpecColors.warning;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(ticket.title,
                                style: theme.textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700)),
                            Text(
                              '${ticket.reporterName} • ${ComplaintCategory.fromRaw(ticket.category).label}',
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                      SpecBadgePill(
                        text: st.label,
                        containerColor: color.withValues(alpha: 0.14),
                        contentColor: color,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(ticket.description, style: theme.textTheme.bodySmall),
                  if (ticket.responseText.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer
                            .withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Reply: ${ticket.responseText}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${ticket.ticketCode} • ${formatShortDate(ticket.createdAtMs)}',
                        style: theme.textTheme.labelSmall
                            ?.copyWith(fontFamily: specMonoFont),
                      ),
                      FilledButton.icon(
                        onPressed: () => showComplaintReplyDialog(
                          context: context,
                          ticket: ticket,
                          onSubmit: (st, reply) =>
                              widget.onRespondComplaint(ticket, st, reply),
                        ),
                        icon: const Icon(Icons.reply_rounded, size: 16),
                        label: Text(ticket.responseText.isNotEmpty
                            ? 'Update'
                            : 'Respond'),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  Widget _buildPayoutsTab(ThemeData theme) {
    final filtered = widget.allWithdrawals
        .where((w) => _payoutFilter == 'ALL' || w.status == _payoutFilter)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 6,
          children: const [
            ('ALL', 'All'),
            ('PENDING', 'Pending'),
            ('DISBURSED', 'Disbursed'),
            ('REJECTED', 'Rejected'),
          ]
              .map((p) => FilterChip(
                    selected: _payoutFilter == p.$1,
                    onSelected: (_) => setState(() => _payoutFilter = p.$1),
                    label: Text(p.$2),
                  ))
              .toList(),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          const SpecEmptyState(
            title: 'No withdrawal requests',
            message: 'Provider payout requests will appear here.',
          )
        else
          ...filtered.map((req) {
            final status = WithdrawalStatus.fromRaw(req.status);
            final color = status == WithdrawalStatus.rejected
                ? SpecColors.emergency
                : status == WithdrawalStatus.pending
                    ? SpecColors.warning
                    : SpecColors.success;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(req.userName,
                                style: theme.textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700)),
                            Text(
                              '${req.bankName} • ${req.accountNumber}',
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(fontFamily: specMonoFont),
                            ),
                            Text(
                              '${req.accountName} • ${formatShortDate(req.createdAtMs)}',
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            formatNgn(req.amountNgn),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontFamily: specMonoFont,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SpecBadgePill(
                            text: status.label,
                            containerColor: color.withValues(alpha: 0.14),
                            contentColor: color,
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (status == WithdrawalStatus.pending) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: SpecColors.success,
                            ),
                            onPressed: () => showPayoutDecisionDialog(
                              context: context,
                              request: req,
                              targetStatus: WithdrawalStatus.disbursed,
                              onConfirm: (note) => widget.onProcessWithdrawal(
                                req,
                                WithdrawalStatus.disbursed,
                                note,
                              ),
                            ),
                            child: const Text('Approve & Pay'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => showPayoutDecisionDialog(
                              context: context,
                              request: req,
                              targetStatus: WithdrawalStatus.rejected,
                              onConfirm: (note) => widget.onProcessWithdrawal(
                                req,
                                WithdrawalStatus.rejected,
                                note,
                              ),
                            ),
                            child: const Text('Reject'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          }),
      ],
    );
  }

  Widget _buildActivityTab(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SpecSectionHeader('Consultations (${widget.allConsultations.length})'),
        const SizedBox(height: 8),
        if (widget.allConsultations.isEmpty)
          Text('No consultations recorded yet.', style: theme.textTheme.bodySmall)
        else
          ...widget.allConsultations.take(15).map((room) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${room.patientName} ↔ ${room.doctorName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall,
                          ),
                          Text(
                            room.specialty.isEmpty ? room.subject : room.specialty,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    SpecBadgePill(text: room.status),
                  ],
                ),
              )),
        const SizedBox(height: 16),
        SpecSectionHeader('Subscriptions (${widget.allSubscriptions.length})'),
        const SizedBox(height: 8),
        ...widget.allSubscriptions.take(15).map((sub) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(sub.userName, style: theme.textTheme.titleSmall),
                        Text('${sub.planLabel} • ${sub.paystackRef}',
                            style: theme.textTheme.labelSmall),
                      ],
                    ),
                  ),
                  Text(
                    formatNgn(sub.amountNgn),
                    style: theme.textTheme.labelLarge
                        ?.copyWith(fontFamily: specMonoFont),
                  ),
                ],
              ),
            )),
        const SizedBox(height: 16),
        SpecSectionHeader('Payments (${widget.allPayments.length})'),
        const SizedBox(height: 8),
        ...widget.allPayments.take(20).map((pay) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(pay.serviceName, style: theme.textTheme.titleSmall),
                        Text(
                          '${pay.payerName} → ${pay.providerName}',
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formatNgn(pay.amountNgn),
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontFamily: specMonoFont,
                      color: SpecColors.success,
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }
}
