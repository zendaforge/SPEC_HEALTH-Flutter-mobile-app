import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../components/spec_components.dart';
import '../data/spec_models.dart';
import '../theme/spec_colors.dart';
import '../theme/spec_theme.dart';

class ProfilePlansScreen extends StatelessWidget {
  final UserProfile profile;
  final VoidCallback onBack;
  final VoidCallback onEditProfile;
  final void Function(bool) onToggleAvailability;
  final void Function(String city, double lat, double lng) onSelectCityPreset;
  final VoidCallback onSignOut;

  const ProfilePlansScreen({
    super.key,
    required this.profile,
    required this.onBack,
    required this.onEditProfile,
    required this.onToggleAvailability,
    required this.onSelectCityPreset,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final role = CareRole.fromRaw(profile.careRole);
    final themeController = context.watch<ThemeController>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Profile & Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SpecAvatarCircle(
                        name: profile.displayName,
                        role: role,
                        size: 62,
                        showOnlineDot: true,
                        isOnline: profile.available,
                        photoBase64: profile.photoBase64,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.displayName,
                              style: theme.textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              profile.email,
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              children: [
                                SpecBadgePill(text: role.shortLabel),
                                if (profile.licenceStatus == 'VERIFIED')
                                  const SpecVerifiedChip()
                                else if (['DECLINED', 'SUSPENDED', 'REMOVED']
                                    .contains(profile.approvalStatus))
                                  SpecBadgePill(
                                    text: profile.approvalStatus,
                                    containerColor:
                                        SpecColors.emergency.withValues(alpha: 0.14),
                                    contentColor: SpecColors.emergency,
                                  )
                                else if (profile.approvalStatus == 'PENDING' ||
                                    profile.licenceStatus == 'PENDING')
                                  const SpecBadgePill(text: 'Pending Review'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (profile.specialty.isNotEmpty)
                    Text('Specialty: ${profile.specialty}'),
                  if (profile.clinicName.isNotEmpty)
                    Text('Facility: ${profile.clinicName}'),
                  if (role.isPractitioner)
                    Text(
                      'Consultation Fee: ${formatNgn(profile.consultationFeeNgn)}',
                    ),
                  if (profile.licenseNumber.isNotEmpty)
                    Text(
                      'License: ${profile.licenseNumber} (${profile.licenceStatus})',
                      style: theme.textTheme.bodySmall,
                    ),
                  const SizedBox(height: 4),
                  Text(
                    'Location: ${profile.city.isEmpty ? "Unset" : profile.city}'
                    '${profile.latitude != null && profile.longitude != null ? " (${profile.latitude!.toStringAsFixed(3)}, ${profile.longitude!.toStringAsFixed(3)})" : ""}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: SwitchListTile(
                title: Text(
                  'Visible & Available Nearby',
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  'Allow nearby patients or practitioners to match and call you.',
                  style: theme.textTheme.bodySmall,
                ),
                value: profile.available,
                onChanged: onToggleAvailability,
              ),
            ),
            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Quick City Coordinates',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: kMajorCityPresets
                        .map((preset) => FilterChip(
                              selected: profile.city.toLowerCase() ==
                                  preset.name.toLowerCase(),
                              onSelected: (_) => onSelectCityPreset(
                                preset.name,
                                preset.lat,
                                preset.lng,
                              ),
                              label: Text(preset.name),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Appearance',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: SpecThemeMode.values
                        .map((m) => FilterChip(
                              selected: themeController.mode == m,
                              onSelected: (_) => themeController.setMode(m),
                              label: Text(m.label),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            FilledButton.icon(
              onPressed: onEditProfile,
              icon: const Icon(Icons.edit_rounded, size: 18),
              label: const Text('Edit Role, Specialty & Fee'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: onSignOut,
              style: OutlinedButton.styleFrom(
                foregroundColor: SpecColors.emergency,
                side: BorderSide(
                  color: SpecColors.emergency.withValues(alpha: 0.45),
                ),
              ),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Sign Out'),
            ),
          ],
        ),
      ),
    );
  }
}
