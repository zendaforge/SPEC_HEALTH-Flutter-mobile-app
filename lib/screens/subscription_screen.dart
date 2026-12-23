import 'package:flutter/material.dart';
import '../components/spec_components.dart';
import '../data/spec_models.dart';
import '../theme/spec_colors.dart';
import '../theme/spec_theme.dart';
import 'paystack_checkout_sheet.dart';

class SubscriptionScreen extends StatefulWidget {
  final UserProfile? profile;
  final List<SubscriptionRecord> subscriptions;
  final void Function(SubscriptionPlan plan, String ref, String mode) onSubscribe;

  const SubscriptionScreen({
    super.key,
    required this.profile,
    required this.subscriptions,
    required this.onSubscribe,
  });

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  SubscriptionPlan _selectedPlan = SubscriptionPlan.monthly;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = isSubscriptionActive(widget.profile);
    final daysLeft = subscriptionDaysLeft(widget.profile);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [SpecColors.navyDeep, SpecColors.navy, SpecColors.tealPrimary],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.medical_services_rounded,
                          color: SpecColors.tealBright),
                      SizedBox(width: 8),
                      Text(
                        'Consultation Pass',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  SpecBadgePill(
                    text: active ? 'Active' : 'Inactive',
                    containerColor: active
                        ? SpecColors.success.withValues(alpha: 0.25)
                        : Colors.white.withValues(alpha: 0.16),
                    contentColor:
                        active ? const Color(0xFF6EE7B7) : Colors.white,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                active
                    ? (daysLeft > 0
                        ? '$daysLeft days remaining'
                        : 'Unlimited Staff Access')
                    : 'Choose a plan to consult',
                style: const TextStyle(
                  fontFamily: specMonoFont,
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (active &&
                  (widget.profile?.subscriptionExpiresAtMs ?? 0) > 0) ...[
                const SizedBox(height: 4),
                Text(
                  'Valid until ${formatExpiryDate(widget.profile!.subscriptionExpiresAtMs)}',
                  style: const TextStyle(
                    color: Color(0xFFBFE7EC),
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              const Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _BenefitChip('Chat'),
                  _BenefitChip('Voice'),
                  _BenefitChip('Video'),
                  _BenefitChip('Docs & Notes'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SpecSectionHeader('Select Duration'),
        const SizedBox(height: 10),
        ...SubscriptionPlan.values.map((plan) {
          final selected = _selectedPlan == plan;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: selected
                  ? theme.colorScheme.primaryContainer.withValues(alpha: 0.55)
                  : theme.colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  width: selected ? 2 : 1,
                  color: selected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outlineVariant,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => setState(() => _selectedPlan = plan),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Icon(
                        selected
                            ? Icons.check_circle_rounded
                            : Icons.schedule_rounded,
                        color: selected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  plan.shortLabel,
                                  style: theme.textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                if (plan.badge.isNotEmpty)
                                  SpecBadgePill(
                                    text: plan.badge,
                                    containerColor:
                                        theme.colorScheme.tertiaryContainer,
                                    contentColor: theme.colorScheme.tertiary,
                                  ),
                              ],
                            ),
                            Text(
                              '${plan.durationDays} days • Verified doctors & hospitals',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        formatNgn(plan.amountNgn),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontFamily: specMonoFont,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 6),
        SizedBox(
          height: 54,
          child: FilledButton.icon(
            onPressed: () {
              showPaystackCheckoutSheet(
                context: context,
                title: 'SPEC_HEALTH • ${_selectedPlan.label}',
                subtitle:
                    'Unlimited consults with verified practitioners & institutions for ${_selectedPlan.durationDays} days.',
                email: widget.profile?.email ?? '',
                amountNgn: _selectedPlan.amountNgn,
                onPaymentSuccess: (ref, mode) {
                  widget.onSubscribe(_selectedPlan, ref, mode);
                },
              );
            },
            icon: const Icon(Icons.lock_rounded, size: 18),
            label: Text(
              'Pay ${formatNgn(_selectedPlan.amountNgn)} • ${_selectedPlan.shortLabel}',
            ),
          ),
        ),
        if (widget.subscriptions.isNotEmpty) ...[
          const SizedBox(height: 20),
          const SpecSectionHeader('History'),
          const SizedBox(height: 10),
          ...widget.subscriptions.map((rec) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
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
                          Row(
                            children: [
                              const Icon(Icons.verified_rounded,
                                  color: SpecColors.success, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                rec.planLabel,
                                style: theme.textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                          Text(
                            '${rec.paystackRef} • ${formatShortDate(rec.createdAtMs)}',
                            style: theme.textTheme.labelSmall
                                ?.copyWith(fontFamily: specMonoFont),
                          ),
                          Text(
                            'Expires ${formatExpiryDate(rec.expiresAtMs)}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      formatNgn(rec.amountNgn),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontFamily: specMonoFont,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ],
    );
  }
}

class _BenefitChip extends StatelessWidget {
  final String text;
  const _BenefitChip(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
