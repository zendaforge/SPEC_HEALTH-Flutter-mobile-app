import 'package:flutter/material.dart';
import '../components/spec_components.dart';
import '../data/spec_models.dart';
import '../theme/spec_colors.dart';

class EmergencyScreen extends StatelessWidget {
  final UserProfile profile;
  final String currentUserId;
  final EmergencyProfile? emergencyProfile;
  final List<EmergencyAlert> activeEmergencies;
  final List<EmergencyAlert> myEmergencies;
  final Future<bool> Function({
    required String fullName,
    required String bloodGroup,
    required String genotype,
    required String allergies,
    required String chronicConditions,
    required String currentMedications,
    required String contactName,
    required String contactPhone,
    required String preferredHospital,
    required String medicalNotes,
    required bool organDonor,
  }) onSaveMedicalId;
  final Future<bool> Function({
    required EmergencyCategory category,
    required EmergencySeverity severity,
    required String description,
    required String contactPhone,
    required String city,
  }) onBroadcastSos;
  final void Function(EmergencyAlert) onRespond;
  final void Function(String alertId, EmergencyStatus status) onUpdateStatus;

  const EmergencyScreen({
    super.key,
    required this.profile,
    required this.currentUserId,
    required this.emergencyProfile,
    required this.activeEmergencies,
    required this.myEmergencies,
    required this.onSaveMedicalId,
    required this.onBroadcastSos,
    required this.onRespond,
    required this.onUpdateStatus,
  });

  void _showSosSheet(BuildContext context) {
    var category = EmergencyCategory.general;
    var severity = EmergencySeverity.critical;
    final descCtrl = TextEditingController();
    final phoneCtrl = TextEditingController(text: profile.phone);
    final cityCtrl = TextEditingController(text: profile.city);
    bool sending = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Broadcast Emergency SOS',
                  style: Theme.of(ctx)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(color: SpecColors.emergency),
                ),
                const SizedBox(height: 4),
                Text(
                  'Nearby hospitals, paramedics, and practitioners will receive your alert and Medical ID summary.',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: EmergencyCategory.values
                      .map((c) => FilterChip(
                            selected: category == c,
                            onSelected: (_) => setState(() => category = c),
                            label: Text(c.label),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: EmergencySeverity.values
                      .map((s) => FilterChip(
                            selected: severity == s,
                            onSelected: (_) => setState(() => severity = s),
                            label: Text(s.label),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  maxLines: 3,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(labelText: 'What happened? *'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Callback Phone'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: cityCtrl,
                  decoration: const InputDecoration(labelText: 'Landmark / City'),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: SpecColors.emergency,
                    ),
                    onPressed: sending || descCtrl.text.trim().length < 2
                        ? null
                        : () async {
                            setState(() => sending = true);
                            final ok = await onBroadcastSos(
                              category: category,
                              severity: severity,
                              description: descCtrl.text.trim(),
                              contactPhone: phoneCtrl.text.trim(),
                              city: cityCtrl.text.trim(),
                            );
                            if (ctx.mounted) {
                              setState(() => sending = false);
                              if (ok) Navigator.pop(ctx);
                            }
                          },
                    child: Text(sending ? 'Sending...' : 'BROADCAST SOS NOW'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showMedIdSheet(BuildContext context) {
    final ep = emergencyProfile;
    final fullNameCtrl = TextEditingController(
      text: ep?.fullName.isNotEmpty == true ? ep!.fullName : profile.displayName,
    );
    var bloodGroup = ep?.bloodGroup ?? 'O+';
    final genotypeCtrl = TextEditingController(text: ep?.genotype ?? '');
    final allergiesCtrl = TextEditingController(text: ep?.allergies ?? '');
    final chronicCtrl = TextEditingController(text: ep?.chronicConditions ?? '');
    final medsCtrl = TextEditingController(text: ep?.currentMedications ?? '');
    final contactNameCtrl =
        TextEditingController(text: ep?.emergencyContactName ?? '');
    final contactPhoneCtrl =
        TextEditingController(text: ep?.emergencyContactPhone ?? '');
    final hospCtrl = TextEditingController(text: ep?.preferredHospital ?? '');
    final notesCtrl = TextEditingController(text: ep?.medicalNotes ?? '');
    var organDonor = ep?.organDonor ?? false;
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Register Emergency Medical ID',
                  style: Theme.of(ctx).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: fullNameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: ['O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-']
                      .map((bg) => FilterChip(
                            selected: bloodGroup == bg,
                            onSelected: (_) => setState(() => bloodGroup = bg),
                            label: Text(bg),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: genotypeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Genotype (e.g., AA, AS, SS)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: allergiesCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Allergies (Drugs, Foods)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: chronicCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Chronic Conditions',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: medsCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Current Medications',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: contactNameCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Emergency Contact Name *',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: contactPhoneCtrl,
                  onChanged: (_) => setState(() {}),
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Emergency Contact Phone *',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: hospCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Preferred Hospital',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: notesCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Additional Emergency Notes',
                  ),
                ),
                const SizedBox(height: 6),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Registered Organ Donor'),
                  value: organDonor,
                  onChanged: (v) => setState(() => organDonor = v),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: saving ||
                            contactNameCtrl.text.trim().isEmpty ||
                            contactPhoneCtrl.text.trim().length < 3
                        ? null
                        : () async {
                            setState(() => saving = true);
                            final ok = await onSaveMedicalId(
                              fullName: fullNameCtrl.text.trim(),
                              bloodGroup: bloodGroup,
                              genotype: genotypeCtrl.text.trim(),
                              allergies: allergiesCtrl.text.trim(),
                              chronicConditions: chronicCtrl.text.trim(),
                              currentMedications: medsCtrl.text.trim(),
                              contactName: contactNameCtrl.text.trim(),
                              contactPhone: contactPhoneCtrl.text.trim(),
                              preferredHospital: hospCtrl.text.trim(),
                              medicalNotes: notesCtrl.text.trim(),
                              organDonor: organDonor,
                            );
                            if (ctx.mounted) {
                              setState(() => saving = false);
                              if (ok) Navigator.pop(ctx);
                            }
                          },
                    child: const Text('Save Emergency Medical ID'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Hero SOS Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: SpecColors.emergency,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.emergency_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Emergency Center',
                          style: theme.textTheme.headlineMedium
                              ?.copyWith(color: Colors.white),
                        ),
                        Text(
                          'Instant SOS dispatch & zero-delay emergency dial',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _showSosSheet(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: SpecColors.emergency,
                        minimumSize: const Size(0, 50),
                      ),
                      icon: const Icon(Icons.warning_rounded, size: 18),
                      label: const Text('Send SOS Alert'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: () => openSystemDialer('112'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white, width: 1.5),
                      minimumSize: const Size(0, 50),
                    ),
                    icon: const Icon(Icons.call_rounded, size: 18),
                    label: const Text('Dial 112'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Medical ID card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: emergencyProfile != null
                  ? SpecColors.emergencyBorder
                  : theme.colorScheme.outlineVariant,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.medical_information_rounded,
                      color: SpecColors.emergency),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Emergency Medical ID',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () => _showMedIdSheet(context),
                    child: Text(emergencyProfile == null ? 'Register' : 'Edit'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (emergencyProfile == null)
                Text(
                  'Save your blood group, allergies, genotype, and emergency contact so responders can treat you faster.',
                  style: theme.textTheme.bodySmall,
                )
              else ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    SpecBadgePill(
                      text: 'Blood: ${emergencyProfile!.bloodGroup}',
                      containerColor: SpecColors.emergencyBg,
                      contentColor: SpecColors.emergency,
                    ),
                    if (emergencyProfile!.genotype.isNotEmpty)
                      SpecBadgePill(
                        text: 'Genotype: ${emergencyProfile!.genotype}',
                      ),
                    if (emergencyProfile!.organDonor)
                      const SpecBadgePill(
                        text: 'Organ Donor',
                        containerColor: SpecColors.successBg,
                        contentColor: SpecColors.success,
                      ),
                  ],
                ),
                if (emergencyProfile!.allergies.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Allergies: ${emergencyProfile!.allergies}',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  'ICE Contact: ${emergencyProfile!.emergencyContactName} (${emergencyProfile!.emergencyContactPhone})',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        SpecSectionHeader('Live SOS Dispatch (${activeEmergencies.length})'),
        const SizedBox(height: 10),
        if (activeEmergencies.isEmpty)
          const SpecEmptyState(
            title: 'No active emergencies',
            message:
                'Active SOS requests in your network appear here in real time for instant response.',
          )
        else
          ...activeEmergencies.map((alert) {
            final dist = haversineKm(profile.latitude, profile.longitude,
                alert.latitude, alert.longitude);
            final isMine = alert.requesterId == currentUserId;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: SpecColors.emergencyBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: SpecColors.emergencyBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      SpecBadgePill(
                        text: alert.severity,
                        containerColor: SpecColors.emergency,
                        contentColor: Colors.white,
                      ),
                      SpecBadgePill(
                        text: EmergencyCategory.fromRaw(alert.category).label,
                      ),
                      SpecDistanceChip(formatDistance(dist)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    alert.requesterName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: SpecColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    alert.description,
                    style: const TextStyle(color: SpecColors.ink, fontSize: 13.5),
                  ),
                  if (alert.bloodGroup.isNotEmpty ||
                      alert.allergies.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Medical ID • Blood: ${alert.bloodGroup.isEmpty ? "?" : alert.bloodGroup}  Allergies: ${alert.allergies.isEmpty ? "None listed" : alert.allergies}',
                      style: const TextStyle(
                        color: SpecColors.emergency,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    '${alert.city.isEmpty ? "Location attached" : alert.city} • ${formatShortDate(alert.createdAtMs)}',
                    style: const TextStyle(
                      color: SpecColors.inkMuted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (alert.contactPhone.isNotEmpty) ...[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => openSystemDialer(alert.contactPhone),
                            icon: const Icon(Icons.call_rounded, size: 16),
                            label: const Text('Call'),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: isMine
                            ? FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: SpecColors.navy,
                                ),
                                onPressed: () => onUpdateStatus(
                                  alert.id,
                                  EmergencyStatus.cancelled,
                                ),
                                child: const Text('Cancel SOS'),
                              )
                            : FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: SpecColors.emergency,
                                ),
                                onPressed: () => onRespond(alert),
                                child: const Text('Accept & Respond'),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),

        if (myEmergencies.isNotEmpty) ...[
          const SizedBox(height: 10),
          const SpecSectionHeader('My Emergency History'),
          const SizedBox(height: 10),
          ...myEmergencies.map((alert) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            EmergencyCategory.fromRaw(alert.category).label,
                            style: theme.textTheme.titleSmall,
                          ),
                          Text(
                            alert.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                          if (alert.responderName != null &&
                              alert.responderName!.isNotEmpty)
                            Text(
                              'Responder: ${alert.responderName}',
                              style: theme.textTheme.labelMedium
                                  ?.copyWith(color: SpecColors.success),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    SpecBadgePill(
                      text: EmergencyStatus.fromRaw(alert.status).label,
                    ),
                  ],
                ),
              )),
        ],
      ],
    );
  }
}
