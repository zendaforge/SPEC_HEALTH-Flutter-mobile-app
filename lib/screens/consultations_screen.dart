import 'package:flutter/material.dart';
import '../components/spec_components.dart';
import '../data/spec_models.dart';
import '../theme/spec_colors.dart';

class ConsultationsScreen extends StatelessWidget {
  final String currentUserId;
  final List<Consultation> consultations;
  final void Function(Consultation) onOpenChat;
  final void Function(Consultation, CallMode) onStartCall;
  final VoidCallback onBrowseDirectory;

  const ConsultationsScreen({
    super.key,
    required this.currentUserId,
    required this.consultations,
    required this.onOpenChat,
    required this.onStartCall,
    required this.onBrowseDirectory,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Consultations', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 2),
        Text(
          'Encrypted chat, voice & video',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 14),
        if (consultations.isEmpty)
          SpecEmptyState(
            title: 'No consultations yet',
            message:
                'Match with a nearby doctor, nurse, pharmacist, lab scientist, or paramedic to start chatting or calling.',
            action: FilledButton(
              onPressed: onBrowseDirectory,
              child: const Text('Find Nearby Practitioner'),
            ),
          )
        else
          ...consultations.map((room) {
            final isDoctorSide = room.doctorId == currentUserId;
            final peerName = isDoctorSide
                ? (room.patientName.isEmpty ? 'Patient' : room.patientName)
                : room.doctorName;
            final peerRole = isDoctorSide
                ? CareRole.patient
                : CareRole.fromRaw(room.doctorRole);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              child: Material(
                color: theme.colorScheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => onOpenChat(room),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        SpecAvatarCircle(
                          name: peerName,
                          role: peerRole,
                          size: 48,
                          showOnlineDot: true,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      peerName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  Text(
                                    formatShortDate(
                                      room.lastMessageAtMs ?? room.updatedAtMs,
                                    ),
                                    style: theme.textTheme.labelSmall,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                room.lastMessage.isEmpty
                                    ? room.subject
                                    : room.lastMessage,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                children: [
                                  SpecBadgePill(
                                    text: room.specialty.isEmpty
                                        ? peerRole.shortLabel
                                        : room.specialty,
                                  ),
                                  if (room.paymentStatus == 'PAID')
                                    const SpecBadgePill(
                                      text: 'PAID',
                                      containerColor: SpecColors.successBg,
                                      contentColor: SpecColors.success,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            IconButton(
                              onPressed: () => onStartCall(room, CallMode.audio),
                              icon: Icon(
                                Icons.call_rounded,
                                size: 20,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            IconButton(
                              onPressed: () => onStartCall(room, CallMode.video),
                              icon: Icon(
                                Icons.video_call_rounded,
                                size: 22,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}
