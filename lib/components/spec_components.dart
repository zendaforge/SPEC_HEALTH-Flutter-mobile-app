import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/media_attachment_helper.dart';
import '../data/spec_models.dart';
import '../theme/spec_colors.dart';
import '../theme/spec_theme.dart';

/// Zero-permission system dialer launcher (safe on both Android & iOS).
Future<void> openSystemDialer(String phone) async {
  final clean = phone.replaceAll(RegExp(r'[^0-9+]'), '');
  final target = clean.isNotEmpty ? clean : '112';
  final uri = Uri(scheme: 'tel', path: target);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri);
  }
}

Color roleAccentColor(CareRole role) {
  switch (role) {
    case CareRole.doctor:
      return SpecColors.roleDoctor;
    case CareRole.specialist:
      return SpecColors.roleSpecialist;
    case CareRole.nurse:
      return SpecColors.roleNurse;
    case CareRole.midwife:
      return SpecColors.roleMidwife;
    case CareRole.pharmacist:
      return SpecColors.rolePharmacist;
    case CareRole.labScientist:
      return SpecColors.roleLab;
    case CareRole.radiologist:
      return SpecColors.roleRadiologist;
    case CareRole.dentist:
      return SpecColors.roleDentist;
    case CareRole.optometrist:
      return SpecColors.roleOptometrist;
    case CareRole.paramedic:
      return SpecColors.roleParamedic;
    case CareRole.institution:
      return SpecColors.roleInstitution;
    case CareRole.therapist:
      return SpecColors.roleTherapist;
    case CareRole.psychologist:
      return SpecColors.rolePsychologist;
    case CareRole.physiotherapist:
      return SpecColors.rolePhysio;
    case CareRole.nutritionist:
      return SpecColors.roleNutritionist;
    case CareRole.agent:
      return SpecColors.roleAgent;
    case CareRole.admin:
      return SpecColors.navy;
    case CareRole.patient:
      return SpecColors.info;
  }
}

IconData roleIcon(CareRole role) {
  switch (role) {
    case CareRole.doctor:
      return Icons.medical_services_rounded;
    case CareRole.specialist:
      return Icons.monitor_heart_rounded;
    case CareRole.nurse:
      return Icons.healing_rounded;
    case CareRole.midwife:
      return Icons.child_care_rounded;
    case CareRole.pharmacist:
      return Icons.local_pharmacy_rounded;
    case CareRole.labScientist:
      return Icons.biotech_rounded;
    case CareRole.radiologist:
      return Icons.document_scanner_rounded;
    case CareRole.dentist:
      return Icons.medication_rounded;
    case CareRole.optometrist:
      return Icons.visibility_rounded;
    case CareRole.paramedic:
      return Icons.emergency_rounded;
    case CareRole.institution:
      return Icons.local_hospital_rounded;
    case CareRole.therapist:
    case CareRole.psychologist:
      return Icons.psychology_rounded;
    case CareRole.physiotherapist:
      return Icons.accessibility_new_rounded;
    case CareRole.nutritionist:
      return Icons.restaurant_rounded;
    case CareRole.agent:
      return Icons.groups_rounded;
    case CareRole.admin:
      return Icons.admin_panel_settings_rounded;
    case CareRole.patient:
      return Icons.person_rounded;
  }
}

class _PulseCrossPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final armW = w * 0.28;
    final armL = w * 0.78;
    final cx = w / 2;
    final cy = h / 2;

    final crossPaint = Paint()..color = Colors.white.withValues(alpha: 0.20);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - armW / 2, cy - armL / 2, armW, armL),
        const Radius.circular(3),
      ),
      crossPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - armL / 2, cy - armW / 2, armL, armW),
        const Radius.circular(3),
      ),
      crossPaint,
    );

    final pulse = Path()
      ..moveTo(w * 0.06, cy)
      ..lineTo(w * 0.28, cy)
      ..lineTo(w * 0.38, h * 0.22)
      ..lineTo(w * 0.50, h * 0.80)
      ..lineTo(w * 0.62, h * 0.34)
      ..lineTo(w * 0.71, cy)
      ..lineTo(w * 0.94, cy);

    final pulsePaint = Paint()
      ..color = SpecColors.tealBright
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(pulse, pulsePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SpecBrandMark extends StatelessWidget {
  final bool darkBackground;
  final String? subtitle;

  const SpecBrandMark({
    super.key,
    this.darkBackground = false,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: const LinearGradient(
              colors: [SpecColors.navyDeep, SpecColors.navy, SpecColors.tealPrimary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: CustomPaint(
              size: const Size(32, 32),
              painter: _PulseCrossPainter(),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      'SPEC_HEALTH',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                        color: darkBackground ? Colors.white : theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: SpecColors.tealBright,
                    ),
                  ),
                ],
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: darkBackground
                        ? const Color(0xFFB3D9DF)
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class SpecThemeToggleButton extends StatelessWidget {
  const SpecThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      onPressed: () => context.read<ThemeController>().toggleLightDark(context),
      tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
      icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
    );
  }
}

class SpecAvatarCircle extends StatelessWidget {
  final String name;
  final CareRole role;
  final double size;
  final bool showOnlineDot;
  final bool isOnline;
  final String? photoBase64;

  const SpecAvatarCircle({
    super.key,
    required this.name,
    required this.role,
    this.size = 46,
    this.showOnlineDot = false,
    this.isOnline = true,
    this.photoBase64,
  });

  @override
  Widget build(BuildContext context) {
    final accent = roleAccentColor(role);
    final Uint8List? bytes = MediaAttachmentHelper.decodeBase64Bytes(photoBase64);
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();
    final display = initials.isEmpty ? 'SH' : initials;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  accent.withValues(alpha: 0.22),
                  accent.withValues(alpha: 0.08),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: ClipOval(
              child: bytes != null
                  ? Image.memory(
                      bytes,
                      width: size,
                      height: size,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Center(
                        child: Text(
                          display,
                          style: TextStyle(
                            fontFamily: specDisplayFont,
                            fontWeight: FontWeight.w800,
                            fontSize: size * 0.34,
                            color: accent,
                          ),
                        ),
                      ),
                    )
                  : Center(
                      child: Text(
                        display,
                        style: TextStyle(
                          fontFamily: specDisplayFont,
                          fontWeight: FontWeight.w800,
                          fontSize: size * 0.34,
                          color: accent,
                        ),
                      ),
                    ),
            ),
          ),
          if (showOnlineDot)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).colorScheme.surface,
                ),
                padding: const EdgeInsets.all(2),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isOnline ? SpecColors.success : const Color(0xFF94A3B8),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class SpecBadgePill extends StatelessWidget {
  final String text;
  final Color? containerColor;
  final Color? contentColor;
  final IconData? icon;

  const SpecBadgePill({
    super.key,
    required this.text,
    this.containerColor,
    this.contentColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = containerColor ?? scheme.primaryContainer;
    final fg = contentColor ?? scheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

class SpecDistanceChip extends StatelessWidget {
  final String distanceText;
  const SpecDistanceChip(this.distanceText, {super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SpecBadgePill(
      text: distanceText,
      containerColor: scheme.secondaryContainer,
      contentColor: scheme.onSecondaryContainer,
      icon: Icons.location_on_rounded,
    );
  }
}

class SpecVerifiedChip extends StatelessWidget {
  final String label;
  const SpecVerifiedChip({super.key, this.label = 'Verified'});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SpecBadgePill(
      text: label,
      containerColor: scheme.tertiaryContainer,
      contentColor: scheme.tertiary,
      icon: Icons.verified_rounded,
    );
  }
}

class SpecMetricTile extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final VoidCallback? onTap;

  const SpecMetricTile({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accent,
    this.onTap,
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
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 3, color: accent),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(11),
                          color: accent.withValues(alpha: 0.12),
                        ),
                        child: Icon(icon, color: accent, size: 19),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          title.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontFamily: specMonoFont,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SpecSectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SpecSectionHeader(
    this.title, {
    super.key,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Row(
            children: [
              Container(
                width: 4,
                height: 18,
                decoration: BoxDecoration(
                  color: SpecColors.tealPrimary,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge,
                ),
              ),
            ],
          ),
        ),
        if (actionLabel != null && onAction != null)
          InkWell(
            onTap: onAction,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                actionLabel!,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class SpecEmptyState extends StatelessWidget {
  final String title;
  final String message;
  final Widget? action;

  const SpecEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              'assets/images/img_spec_empty.jpg',
              width: 118,
              height: 118,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 12),
          Text(title, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          if (action != null) ...[
            const SizedBox(height: 14),
            action!,
          ],
        ],
      ),
    );
  }
}

class SpecEmergencyBanner extends StatelessWidget {
  final VoidCallback onOpenEmergency;
  final VoidCallback onDialEmergency;
  final int activeCount;

  const SpecEmergencyBanner({
    super.key,
    required this.onOpenEmergency,
    required this.onDialEmergency,
    this.activeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpenEmergency,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [SpecColors.emergencyDark, SpecColors.emergency],
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.emergency_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activeCount > 0
                          ? 'Emergency Hub • $activeCount Active SOS'
                          : '24/7 Emergency & SOS',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Medical ID, live dispatch & nearest ER',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: onDialEmergency,
                  borderRadius: BorderRadius.circular(12),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                    child: Text(
                      'Dial 112',
                      style: TextStyle(
                        fontFamily: specMonoFont,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: SpecColors.emergency,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
