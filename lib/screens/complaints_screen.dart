import 'package:flutter/material.dart';
import '../components/spec_components.dart';
import '../data/spec_models.dart';

class ComplaintsScreen extends StatelessWidget {
  final List<ComplaintTicket> tickets;
  final VoidCallback onBack;
  final Future<bool> Function({
    required String facilityName,
    required ComplaintCategory category,
    required CasePriority severity,
    required String title,
    required String description,
  }) onSubmit;

  const ComplaintsScreen({
    super.key,
    required this.tickets,
    required this.onBack,
    required this.onSubmit,
  });

  void _showNewTicketSheet(BuildContext context) {
    final titleCtrl = TextEditingController();
    final facilityCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    var category = ComplaintCategory.clinicalCare;
    var severity = CasePriority.medium;
    bool submitting = false;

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
                Text('New Feedback Ticket',
                    style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(labelText: 'Subject *'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: facilityCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Facility / Practitioner (optional)',
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: ComplaintCategory.values
                      .map((c) => FilterChip(
                            selected: category == c,
                            onSelected: (_) => setState(() => category = c),
                            label: Text(c.label),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  children: CasePriority.values
                      .map((p) => FilterChip(
                            selected: severity == p,
                            onSelected: (_) => setState(() => severity = p),
                            label: Text(p.label),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  onChanged: (_) => setState(() {}),
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Details *'),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 50,
                  child: FilledButton(
                    onPressed: submitting ||
                            titleCtrl.text.trim().isEmpty ||
                            descCtrl.text.trim().isEmpty
                        ? null
                        : () async {
                            setState(() => submitting = true);
                            final ok = await onSubmit(
                              facilityName: facilityCtrl.text.trim(),
                              category: category,
                              severity: severity,
                              title: titleCtrl.text.trim(),
                              description: descCtrl.text.trim(),
                            );
                            if (ctx.mounted) {
                              setState(() => submitting = false);
                              if (ok) Navigator.pop(ctx);
                            }
                          },
                    child: Text(submitting ? 'Submitting…' : 'Submit Ticket'),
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
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Feedback & Complaints'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FilledButton.icon(
            onPressed: () => _showNewTicketSheet(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Submit Feedback or Complaint'),
          ),
          const SizedBox(height: 14),
          if (tickets.isEmpty)
            const SpecEmptyState(
              title: 'No feedback tickets',
              message:
                  'Share clinical care, billing, or call quality feedback with SPEC_HEALTH operations.',
            )
          else
            ...tickets.map((t) {
              final st = ComplaintStatus.fromRaw(t.status);
              final Color bg;
              final Color fg;
              switch (st) {
                case ComplaintStatus.resolved:
                case ComplaintStatus.closed:
                  bg = theme.colorScheme.tertiaryContainer;
                  fg = theme.colorScheme.tertiary;
                  break;
                case ComplaintStatus.inProgress:
                case ComplaintStatus.underReview:
                  bg = theme.colorScheme.primaryContainer;
                  fg = theme.colorScheme.primary;
                  break;
                default:
                  bg = theme.colorScheme.secondaryContainer;
                  fg = theme.colorScheme.onSecondaryContainer;
              }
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
                          child: Text(
                            t.title,
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        SpecBadgePill(
                          text: st.label,
                          containerColor: bg,
                          contentColor: fg,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(t.description, style: theme.textTheme.bodySmall),
                    if (t.responseText.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer
                              .withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Admin Response',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            Text(
                              t.responseText,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      '${t.ticketCode} • ${ComplaintCategory.fromRaw(t.category).label} • ${formatShortDate(t.createdAtMs)}',
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
