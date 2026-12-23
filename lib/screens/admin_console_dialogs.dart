import 'package:flutter/material.dart';
import '../data/spec_models.dart';
import '../theme/spec_colors.dart';

Future<void> showComplaintReplyDialog({
  required BuildContext context,
  required ComplaintTicket ticket,
  required void Function(ComplaintStatus status, String reply) onSubmit,
}) {
  final current = ComplaintStatus.fromRaw(ticket.status);
  var status = (current == ComplaintStatus.open ||
          current == ComplaintStatus.submitted)
      ? ComplaintStatus.underReview
      : current;
  final replyCtrl = TextEditingController(text: ticket.responseText);

  return showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Respond to Ticket'),
            Text(
              '${ticket.ticketCode} • ${ticket.reporterName}',
              style: Theme.of(ctx).textTheme.labelMedium,
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                ticket.title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                ticket.description,
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ComplaintStatus.underReview,
                  ComplaintStatus.inProgress,
                  ComplaintStatus.resolved,
                  ComplaintStatus.closed,
                ]
                    .map((s) => FilterChip(
                          selected: status == s,
                          onSelected: (_) => setState(() => status = s),
                          label: Text(s.label),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: replyCtrl,
                maxLines: 3,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Admin response',
                  hintText: 'Write a clear resolution or follow-up…',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: replyCtrl.text.trim().isEmpty
                ? null
                : () {
                    onSubmit(status, replyCtrl.text.trim());
                    Navigator.pop(ctx);
                  },
            child: const Text('Send Reply'),
          ),
        ],
      ),
    ),
  );
}

Future<void> showPayoutDecisionDialog({
  required BuildContext context,
  required WithdrawalRequest request,
  required WithdrawalStatus targetStatus,
  required void Function(String note) onConfirm,
}) {
  final isApprove = targetStatus == WithdrawalStatus.disbursed ||
      targetStatus == WithdrawalStatus.approved;
  final noteCtrl = TextEditingController(
    text: isApprove
        ? 'Approved & disbursed to bank'
        : 'Declined by admin review',
  );

  return showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(
        isApprove ? 'Approve & Disburse Payout?' : 'Reject Withdrawal?',
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${formatNgn(request.amountNgn)} to ${request.userName}',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            '${request.bankName} • ${request.accountNumber}\n${request.accountName}',
            style: Theme.of(ctx).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: noteCtrl,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Note for provider'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor:
                isApprove ? SpecColors.success : SpecColors.emergency,
          ),
          onPressed: () {
            onConfirm(noteCtrl.text.trim());
            Navigator.pop(ctx);
          },
          child: Text(isApprove ? 'Confirm Payout' : 'Reject'),
        ),
      ],
    ),
  );
}

Future<void> showAdminConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = true,
  required VoidCallback onConfirm,
}) {
  return showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: destructive
                ? SpecColors.emergency
                : Theme.of(ctx).colorScheme.primary,
          ),
          onPressed: () {
            onConfirm();
            Navigator.pop(ctx);
          },
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
}
