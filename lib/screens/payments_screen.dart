import 'package:flutter/material.dart';
import '../components/spec_components.dart';
import '../data/spec_models.dart';
import '../theme/spec_colors.dart';

class PaymentsScreen extends StatelessWidget {
  final String currentUserId;
  final List<PaymentRecord> payments;
  final VoidCallback onBack;
  final VoidCallback onNewPayment;

  const PaymentsScreen({
    super.key,
    required this.currentUserId,
    required this.payments,
    required this.onBack,
    required this.onNewPayment,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalPaid = payments
        .where((p) => p.payerId == currentUserId && p.status == 'PAID')
        .fold<int>(0, (s, p) => s + p.amountNgn);
    final totalReceived = payments
        .where((p) => p.providerId == currentUserId && p.status == 'PAID')
        .fold<int>(0, (s, p) => s + p.amountNgn);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Payments & Receipts'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: SpecMetricTile(
                  title: 'Total Paid',
                  value: formatNgn(totalPaid, zeroAsFree: false),
                  subtitle: 'Consultations & labs',
                  icon: Icons.receipt_long_rounded,
                  accent: SpecColors.navy,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SpecMetricTile(
                  title: 'Received',
                  value: formatNgn(totalReceived, zeroAsFree: false),
                  subtitle: 'Provider earnings',
                  icon: Icons.receipt_long_rounded,
                  accent: SpecColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: onNewPayment,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Record New Service Payment'),
          ),
          const SizedBox(height: 14),
          if (payments.isEmpty)
            SpecEmptyState(
              title: 'No payment receipts yet',
              message:
                  'Pay for consultations, lab panels, nursing care or HMO authorizations — receipts sync instantly.',
              action: FilledButton(
                onPressed: onNewPayment,
                child: const Text('Pay for a Service'),
              ),
            )
          else
            ...payments.map((p) {
              final isPayer = p.payerId == currentUserId;
              final method = PaymentMethod.fromRaw(p.paymentMethod);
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
                            p.serviceName.isEmpty ? p.serviceType : p.serviceName,
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text(
                          '${isPayer ? "-" : "+"}${formatNgn(p.amountNgn)}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: isPayer
                                ? theme.colorScheme.onSurface
                                : SpecColors.success,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isPayer
                          ? 'To: ${p.providerName}'
                          : 'From: ${p.payerName}',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: [
                        SpecBadgePill(
                          text: p.status,
                          containerColor: SpecColors.successBg,
                          contentColor: SpecColors.success,
                        ),
                        SpecBadgePill(
                          text: method.label,
                          containerColor: theme.colorScheme.secondaryContainer,
                          contentColor: theme.colorScheme.onSecondaryContainer,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Ref: ${p.paymentReference}',
                            style: theme.textTheme.labelSmall),
                        Text(formatShortDate(p.createdAtMs),
                            style: theme.textTheme.labelSmall),
                      ],
                    ),
                    if (p.insuranceRef.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        'Auth Ref: ${p.insuranceRef}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: SpecColors.info,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
