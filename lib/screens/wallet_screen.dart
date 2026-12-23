import 'package:flutter/material.dart';
import '../components/spec_components.dart';
import '../data/spec_models.dart';
import '../theme/spec_colors.dart';
import '../theme/spec_theme.dart';

class WalletScreen extends StatefulWidget {
  final String currentUserId;
  final UserProfile? profile;
  final WalletAccount? wallet;
  final List<PaymentRecord> payments;
  final List<WithdrawalRequest> withdrawals;
  final VoidCallback onEnsureWallet;
  final void Function(String bankName, String accountNumber, String accountName)
      onSaveBankDetails;
  final void Function(
    int amountNgn,
    String bankName,
    String accountNumber,
    String accountName,
  ) onRequestWithdrawal;

  const WalletScreen({
    super.key,
    required this.currentUserId,
    required this.profile,
    required this.wallet,
    required this.payments,
    required this.withdrawals,
    required this.onEnsureWallet,
    required this.onSaveBankDetails,
    required this.onRequestWithdrawal,
  });

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.onEnsureWallet());
  }

  void _showBankDialog(String bankName, String acctNo, String acctName) {
    String selectedBank = bankName;
    final numCtrl = TextEditingController(text: acctNo);
    final nameCtrl = TextEditingController(text: acctName);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Payout Bank Account'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: kSpecNigerianBanks.contains(selectedBank)
                    ? selectedBank
                    : null,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Bank Name'),
                items: kSpecNigerianBanks
                    .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                    .toList(),
                onChanged: (v) => setState(() => selectedBank = v ?? ''),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: numCtrl,
                keyboardType: TextInputType.number,
                maxLength: 12,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Account Number',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: nameCtrl,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(labelText: 'Account Name'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: selectedBank.isEmpty ||
                      numCtrl.text.trim().length < 6 ||
                      nameCtrl.text.trim().isEmpty
                  ? null
                  : () {
                      widget.onSaveBankDetails(
                        selectedBank,
                        numCtrl.text.trim(),
                        nameCtrl.text.trim(),
                      );
                      Navigator.pop(ctx);
                    },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showWithdrawDialog(
    int balance,
    String bankName,
    String acctNo,
    String acctName,
  ) {
    final amtCtrl =
        TextEditingController(text: balance > 0 ? balance.toString() : '');
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final amt = int.tryParse(amtCtrl.text) ?? 0;
          return AlertDialog(
            title: const Text('Request Withdrawal'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Available: ${formatNgn(balance, zeroAsFree: false)}\nTo: $bankName • $acctNo',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amtCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(labelText: 'Amount (₦)'),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: amt >= 100 && amt <= balance
                    ? () {
                        widget.onRequestWithdrawal(
                          amt,
                          bankName,
                          acctNo,
                          acctName,
                        );
                        Navigator.pop(ctx);
                      }
                    : null,
                child: const Text('Submit Request'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final balance = widget.wallet?.balanceNgn ?? 0;
    final pending = widget.wallet?.pendingWithdrawalNgn ?? 0;
    final earned = widget.wallet?.totalEarnedNgn ?? 0;
    final withdrawn = widget.wallet?.totalWithdrawnNgn ?? 0;

    final bankName = (widget.wallet?.bankName.isNotEmpty == true)
        ? widget.wallet!.bankName
        : (widget.profile?.bankName ?? '');
    final acctNo = (widget.wallet?.accountNumber.isNotEmpty == true)
        ? widget.wallet!.accountNumber
        : (widget.profile?.accountNumber ?? '');
    final acctName = (widget.wallet?.accountName.isNotEmpty == true)
        ? widget.wallet!.accountName
        : (widget.profile?.accountName ?? '');
    final hasBank =
        bankName.isNotEmpty && acctNo.isNotEmpty && acctName.isNotEmpty;

    final credits = widget.payments
        .where((p) => p.providerId == widget.currentUserId && p.status == 'PAID')
        .toList();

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
                      Icon(Icons.account_balance_wallet_rounded,
                          color: SpecColors.tealBright),
                      SizedBox(width: 8),
                      Text(
                        'Provider Wallet',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  SpecBadgePill(
                    text: 'Real-time',
                    containerColor: Colors.white.withValues(alpha: 0.16),
                    contentColor: Colors.white,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                formatNgn(balance, zeroAsFree: false),
                style: const TextStyle(
                  fontFamily: specMonoFont,
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _WalletStatChip(
                      'Earned',
                      formatNgn(earned, zeroAsFree: false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _WalletStatChip(
                      'Pending',
                      formatNgn(pending, zeroAsFree: false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _WalletStatChip(
                      'Paid Out',
                      formatNgn(withdrawn, zeroAsFree: false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: SpecColors.navyDeep,
                      ),
                      onPressed: () {
                        if (hasBank) {
                          _showWithdrawDialog(balance, bankName, acctNo, acctName);
                        } else {
                          _showBankDialog(bankName, acctNo, acctName);
                        }
                      },
                      icon: const Icon(Icons.arrow_upward_rounded, size: 18),
                      label: Text(hasBank ? 'Withdraw' : 'Link Bank'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(color: Colors.white.withValues(alpha: 0.4)),
                    ),
                    onPressed: () => _showBankDialog(bankName, acctNo, acctName),
                    child: const Icon(Icons.edit_rounded, size: 18),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.account_balance_rounded,
                    color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasBank ? bankName : 'No payout bank linked',
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      hasBank
                          ? '$acctNo • $acctName'
                          : 'Add your bank account to withdraw',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SpecSectionHeader('Withdrawals (${widget.withdrawals.length})'),
        const SizedBox(height: 10),
        if (widget.withdrawals.isEmpty)
          Text(
            'No withdrawal requests yet.',
            style: theme.textTheme.bodySmall,
          )
        else
          ...widget.withdrawals.map((req) {
            final status = WithdrawalStatus.fromRaw(req.status);
            final color = status == WithdrawalStatus.rejected
                ? SpecColors.emergency
                : (status == WithdrawalStatus.pending
                    ? SpecColors.warning
                    : SpecColors.success);
            return Container(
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
                        Text(
                          '${req.bankName} • ${req.accountNumber}',
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${req.reference} • ${formatShortDate(req.createdAtMs)}',
                          style: theme.textTheme.labelSmall
                              ?.copyWith(fontFamily: specMonoFont),
                        ),
                        if (req.adminNote.isNotEmpty)
                          Text(req.adminNote, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '-${formatNgn(req.amountNgn)}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontFamily: specMonoFont,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      SpecBadgePill(
                        text: status.label,
                        containerColor: color.withValues(alpha: 0.14),
                        contentColor: color,
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        const SizedBox(height: 18),
        SpecSectionHeader('Earnings (${credits.length})'),
        const SizedBox(height: 10),
        if (credits.isEmpty)
          Text(
            'Service payments from patients appear here in real time.',
            style: theme.textTheme.bodySmall,
          )
        else
          ...credits.map((pay) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: SpecColors.success.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.arrow_downward_rounded,
                        color: SpecColors.success,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pay.serviceName,
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '${pay.payerName} • ${formatShortDate(pay.createdAtMs)}',
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '+${formatNgn(pay.amountNgn)}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontFamily: specMonoFont,
                        fontWeight: FontWeight.w700,
                        color: SpecColors.success,
                      ),
                    ),
                  ],
                ),
              )),
      ],
    );
  }
}

class _WalletStatChip extends StatelessWidget {
  final String label;
  final String value;
  const _WalletStatChip(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xFFBFE7EC), fontSize: 10.5),
          ),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: specMonoFont,
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
