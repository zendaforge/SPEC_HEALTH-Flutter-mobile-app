import 'package:flutter/material.dart';
import '../components/spec_components.dart';
import '../data/spec_models.dart';
import '../theme/spec_colors.dart';

class NotificationsScreen extends StatelessWidget {
  final List<NotificationItem> items;
  final VoidCallback onBack;
  final void Function(String id) onMarkRead;

  const NotificationsScreen({
    super.key,
    required this.items,
    required this.onBack,
    required this.onMarkRead,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Notifications'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: items.isEmpty
            ? const [
                SpecEmptyState(
                  title: 'All caught up',
                  message:
                      'Alerts about consultations, emergency dispatches, and receipts will appear here.',
                ),
              ]
            : items.map((n) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: !n.readFlag
                        ? (isDark
                            ? theme.colorScheme.primaryContainer
                                .withValues(alpha: 0.45)
                            : SpecColors.tealSoft)
                        : theme.colorScheme.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(color: theme.colorScheme.outlineVariant),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        if (!n.readFlag) onMarkRead(n.id);
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    n.title,
                                    style: theme.textTheme.titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                if (!n.readFlag)
                                  const SpecBadgePill(text: 'New'),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(n.body, style: theme.textTheme.bodySmall),
                            const SizedBox(height: 4),
                            Text(
                              formatShortDate(n.createdAtMs),
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
      ),
    );
  }
}
