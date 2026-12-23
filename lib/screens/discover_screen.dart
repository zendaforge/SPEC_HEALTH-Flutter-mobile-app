import 'package:flutter/material.dart';
import '../components/spec_components.dart';
import '../data/spec_location_helper.dart';
import '../data/spec_models.dart';
import '../theme/spec_colors.dart';

class DiscoverScreen extends StatefulWidget {
  final UserProfile profile;
  final String currentUserId;
  final List<DirectoryEntry> directory;
  final List<Institution> institutions;
  final void Function(String city, double lat, double lng) onUpdateGps;
  final void Function(CareRole?) onAutoMatch;
  final void Function(DirectoryEntry) onChatWithPeer;
  final void Function(DirectoryEntry, bool isVideo) onCallWithPeer;
  final void Function(DirectoryEntry) onPayForPeer;
  final void Function(Institution) onPayForInstitution;
  final VoidCallback onRegisterInstitution;
  final void Function(String) onNotify;

  const DiscoverScreen({
    super.key,
    required this.profile,
    required this.currentUserId,
    required this.directory,
    required this.institutions,
    required this.onUpdateGps,
    required this.onAutoMatch,
    required this.onChatWithPeer,
    required this.onCallWithPeer,
    required this.onPayForPeer,
    required this.onPayForInstitution,
    required this.onRegisterInstitution,
    required this.onNotify,
  });

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  int _tab = 0;
  String _query = '';
  CareRole? _selectedRole;
  InstitutionType? _selectedInstType;

  Future<void> _fetchGps() async {
    try {
      final c = await fetchCurrentCoordinates();
      widget.onUpdateGps(
        widget.profile.city.isEmpty ? 'My GPS Location' : widget.profile.city,
        c.latitude,
        c.longitude,
      );
    } catch (e) {
      widget.onNotify(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final q = _query.trim().toLowerCase();

    final filteredPeers = widget.directory
        .where((e) => e.userId != widget.currentUserId)
        .where((e) =>
            _selectedRole == null || CareRole.fromRaw(e.careRole) == _selectedRole)
        .where((e) =>
            q.isEmpty ||
            e.displayName.toLowerCase().contains(q) ||
            e.specialty.toLowerCase().contains(q) ||
            e.city.toLowerCase().contains(q) ||
            e.clinicName.toLowerCase().contains(q) ||
            CareRole.fromRaw(e.careRole).label.toLowerCase().contains(q))
        .toList()
      ..sort((a, b) {
        final da = haversineKm(widget.profile.latitude, widget.profile.longitude,
                a.latitude, a.longitude) ??
            99999;
        final db = haversineKm(widget.profile.latitude, widget.profile.longitude,
                b.latitude, b.longitude) ??
            99999;
        return da.compareTo(db);
      });

    final filteredInstitutions = widget.institutions
        .where((i) =>
            _selectedInstType == null ||
            InstitutionType.fromRaw(i.institutionType) == _selectedInstType)
        .where((i) =>
            q.isEmpty ||
            i.name.toLowerCase().contains(q) ||
            i.city.toLowerCase().contains(q) ||
            i.servicesSummary.toLowerCase().contains(q))
        .toList()
      ..sort((a, b) {
        final da = haversineKm(widget.profile.latitude, widget.profile.longitude,
                a.latitude, a.longitude) ??
            99999;
        final db = haversineKm(widget.profile.latitude, widget.profile.longitude,
                b.latitude, b.longitude) ??
            99999;
        return da.compareTo(db);
      });

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Discover', style: theme.textTheme.headlineMedium),
                  Text(
                    'Nearby clinicians, hospitals & labs',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            OutlinedButton.icon(
              onPressed: _fetchGps,
              icon: const Icon(Icons.my_location_rounded, size: 16),
              label: const Text('GPS'),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Segmented tabs
        Row(
          children: [
            Expanded(
              child: _SegTabButton(
                label: 'Practitioners (${filteredPeers.length})',
                selected: _tab == 0,
                selectedColor: theme.colorScheme.primary,
                onTap: () => setState(() => _tab = 0),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SegTabButton(
                label: 'Hospitals & Labs (${filteredInstitutions.length})',
                selected: _tab == 1,
                selectedColor: SpecColors.navy,
                onTap: () => setState(() => _tab = 1),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            hintText: _tab == 0
                ? 'Search doctor, nurse, lab, city…'
                : 'Search hospital, lab, pharmacy…',
            prefixIcon: const Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 12),

        if (_tab == 0) ...[
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    selected: _selectedRole == null,
                    onSelected: (_) => setState(() => _selectedRole = null),
                    label: const Text('All'),
                  ),
                ),
                ...CareRole.practitionerFilters.map((r) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        selected: _selectedRole == r,
                        onSelected: (_) => setState(
                          () => _selectedRole = _selectedRole == r ? null : r,
                        ),
                        label: Text(r.shortLabel),
                      ),
                    )),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => widget.onAutoMatch(_selectedRole),
            icon: const Icon(Icons.auto_awesome_rounded, size: 18),
            label: Text(
              _selectedRole != null
                  ? 'Auto-Match Nearest ${_selectedRole!.shortLabel}'
                  : 'Auto-Match Nearest Practitioner',
            ),
          ),
          const SizedBox(height: 12),
          if (filteredPeers.isEmpty)
            const SpecEmptyState(
              title: 'No practitioners found',
              message:
                  'Switch filters or invite doctors, nurses, pharmacists, labs, and paramedics to join SPEC_HEALTH.',
            )
          else
            ...filteredPeers.map((entry) {
              final r = CareRole.fromRaw(entry.careRole);
              final dist = haversineKm(widget.profile.latitude,
                  widget.profile.longitude, entry.latitude, entry.longitude);
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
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
                          role: r,
                          size: 50,
                          showOnlineDot: true,
                          isOnline: entry.available,
                          photoBase64: entry.photoBase64,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.displayName,
                                style: theme.textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                '${entry.specialty.isEmpty ? r.label : entry.specialty}${entry.clinicName.isNotEmpty ? " • ${entry.clinicName}" : ""}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        if (entry.licenceStatus == 'VERIFIED')
                          const SpecVerifiedChip(),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        SpecBadgePill(
                          text: r.shortLabel,
                          containerColor: roleAccentColor(r).withValues(alpha: 0.14),
                          contentColor: roleAccentColor(r),
                        ),
                        SpecDistanceChip(formatDistance(dist)),
                        SpecBadgePill(text: formatNgn(entry.consultationFeeNgn)),
                      ],
                    ),
                    if (entry.bio.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        entry.bio,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => widget.onChatWithPeer(entry),
                            icon: const Icon(Icons.forum_rounded, size: 16),
                            label: const Text('Chat'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => widget.onCallWithPeer(entry, false),
                            icon: const Icon(Icons.call_rounded, size: 16),
                            label: const Text('Call'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => widget.onCallWithPeer(entry, true),
                            icon: const Icon(Icons.video_call_rounded, size: 16),
                            label: const Text('Video'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => widget.onPayForPeer(entry),
                        icon: const Icon(Icons.payments_rounded, size: 16),
                        label: Text(
                          'Book & Pay (${formatNgn(entry.consultationFeeNgn)})',
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ] else ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: SpecColors.navy,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    'assets/images/img_spec_institution.jpg',
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Register a Hospital, Lab or Pharmacy',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Add 24/7 emergency hotlines, services & GPS location.',
                        style: TextStyle(
                          color: Color(0xFFCDE5E8),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        onPressed: widget.onRegisterInstitution,
                        icon: const Icon(Icons.add_business_rounded, size: 16),
                        label: const Text('Register Facility'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    selected: _selectedInstType == null,
                    onSelected: (_) => setState(() => _selectedInstType = null),
                    label: const Text('All'),
                  ),
                ),
                ...InstitutionType.values.map((t) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        selected: _selectedInstType == t,
                        onSelected: (_) => setState(() =>
                            _selectedInstType = _selectedInstType == t ? null : t),
                        label: Text(t.shortLabel),
                      ),
                    )),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (filteredInstitutions.isEmpty)
            SpecEmptyState(
              title: 'No facilities registered yet',
              message:
                  'Register the first hospital, clinic, diagnostic lab, pharmacy, or emergency center in your area.',
              action: FilledButton(
                onPressed: widget.onRegisterInstitution,
                child: const Text('Register Hospital / Lab'),
              ),
            )
          else
            ...filteredInstitutions.map((inst) {
              final type = InstitutionType.fromRaw(inst.institutionType);
              final dist = haversineKm(widget.profile.latitude,
                  widget.profile.longitude, inst.latitude, inst.longitude);
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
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
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: SpecColors.tealSoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.local_hospital_rounded,
                            color: SpecColors.navy,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                inst.name,
                                style: theme.textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                '${type.label} • ${inst.city}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        if (inst.verificationStatus == 'VERIFIED')
                          const SpecVerifiedChip(),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        SpecDistanceChip(formatDistance(dist)),
                        if (inst.acceptingEmergency)
                          const SpecBadgePill(
                            text: '24/7 ER',
                            containerColor: SpecColors.emergencyBg,
                            contentColor: SpecColors.emergency,
                          ),
                        SpecBadgePill(text: inst.operatingHours),
                      ],
                    ),
                    if (inst.servicesSummary.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(inst.servicesSummary, style: theme.textTheme.bodySmall),
                    ],
                    if (inst.capacityNote.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Capacity: ${inst.capacityNote}',
                        style: theme.textTheme.labelMedium
                            ?.copyWith(color: SpecColors.success),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => openSystemDialer(inst.hotline),
                            icon: const Icon(Icons.call_rounded, size: 16),
                            label: const Text('Call'),
                          ),
                        ),
                        if (inst.emergencyHotline.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () =>
                                  openSystemDialer(inst.emergencyHotline),
                              child: const Text(
                                'ER Line',
                                style: TextStyle(color: SpecColors.emergency),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => widget.onPayForInstitution(inst),
                            icon: const Icon(Icons.payments_rounded, size: 16),
                            label: const Text('Book'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ],
    );
  }
}

class _SegTabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;

  const _SegTabButton({
    required this.label,
    required this.selected,
    required this.selectedColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: selected ? selectedColor : theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? selectedColor : theme.colorScheme.outlineVariant,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          height: 46,
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge?.copyWith(
                color: selected ? Colors.white : theme.colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
