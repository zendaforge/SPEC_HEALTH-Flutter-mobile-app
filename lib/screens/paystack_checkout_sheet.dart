import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../data/spec_models.dart';
import '../theme/spec_colors.dart';
import '../theme/spec_theme.dart';

/// Optional live Paystack public key passed via `--dart-define=PAYSTACK_PUBLIC_KEY=pk_...`
const String kPaystackPublicKey =
    String.fromEnvironment('PAYSTACK_PUBLIC_KEY', defaultValue: '');

bool isPaystackLiveConfigured() {
  final key = kPaystackPublicKey.trim();
  return key.startsWith('pk_') && !key.toLowerCase().contains('replace_with');
}

Future<void> showPaystackCheckoutSheet({
  required BuildContext context,
  required String title,
  required String subtitle,
  required String email,
  required int amountNgn,
  bool creditsProviderWallet = false,
  required void Function(String reference, String mode) onPaymentSuccess,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _PaystackCheckoutContent(
      title: title,
      subtitle: subtitle,
      email: email,
      amountNgn: amountNgn,
      creditsProviderWallet: creditsProviderWallet,
      onPaymentSuccess: onPaymentSuccess,
    ),
  );
}

class _PaystackCheckoutContent extends StatefulWidget {
  final String title;
  final String subtitle;
  final String email;
  final int amountNgn;
  final bool creditsProviderWallet;
  final void Function(String reference, String mode) onPaymentSuccess;

  const _PaystackCheckoutContent({
    required this.title,
    required this.subtitle,
    required this.email,
    required this.amountNgn,
    required this.creditsProviderWallet,
    required this.onPaymentSuccess,
  });

  @override
  State<_PaystackCheckoutContent> createState() =>
      _PaystackCheckoutContentState();
}

class _PaystackCheckoutContentState extends State<_PaystackCheckoutContent> {
  final String _txRef =
      'SPH-PSK-${const Uuid().v4().substring(0, 10).toUpperCase()}';
  bool _showWebView = false;
  bool _processing = false;
  String? _error;
  WebViewController? _webController;

  void _openLiveWebView() {
    final safeKey = kPaystackPublicKey.replaceAll("'", '');
    final safeEmail =
        (widget.email.isEmpty ? 'patient@spechealth.app' : widget.email)
            .replaceAll("'", '');
    final amountKobo = widget.amountNgn * 100;
    final html = '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <script src="https://js.paystack.co/v1/inline.js"></script>
</head>
<body style="margin:0;padding:16px;font-family:sans-serif;text-align:center;">
  <p id="status">Opening Paystack...</p>
  <script>
    function launchPay() {
      if (typeof PaystackPop === 'undefined') {
        setTimeout(launchPay, 300);
        return;
      }
      document.getElementById('status').innerText = 'Completing secure checkout...';
      var handler = PaystackPop.setup({
        key: '$safeKey',
        email: '$safeEmail',
        amount: $amountKobo,
        currency: 'NGN',
        ref: '$_txRef',
        onClose: function() { FlutterPaystack.postMessage('CLOSE'); },
        callback: function(response) { FlutterPaystack.postMessage('OK:' + response.reference); }
      });
      handler.openIframe();
    }
    launchPay();
  </script>
</body>
</html>
''';
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'FlutterPaystack',
        onMessageReceived: (msg) {
          if (msg.message.startsWith('OK:')) {
            final ref = msg.message.substring(3).trim();
            Navigator.pop(context);
            widget.onPaymentSuccess(
              ref.isEmpty ? _txRef : ref,
              'PAYSTACK_LIVE',
            );
          } else {
            setState(() {
              _showWebView = false;
              _error = 'Checkout cancelled before completion.';
            });
          }
        },
      )
      ..loadHtmlString(html, baseUrl: 'https://checkout.paystack.com');
    setState(() {
      _webController = controller;
      _showWebView = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final liveConfigured = isPaystackLiveConfigured();

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.credit_card_rounded,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Paystack Checkout',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        liveConfigured ? 'Live Gateway' : 'Sandbox Mode',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: liveConfigured
                              ? SpecColors.success
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (_showWebView && _webController != null)
              SizedBox(
                height: 460,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: WebViewWidget(controller: _webController!),
                ),
              )
            else ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(widget.subtitle, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('Total', style: theme.textTheme.labelMedium),
                        Text(
                          formatNgn(widget.amountNgn),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontFamily: specMonoFont,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ref: $_txRef',
                      style: theme.textTheme.labelSmall
                          ?.copyWith(fontFamily: specMonoFont),
                    ),
                  ],
                ),
              ),
              if (widget.creditsProviderWallet) ...[
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: SpecColors.successBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.account_balance_wallet_rounded,
                        color: SpecColors.success,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Auto-credits provider wallet in real time.',
                          style: TextStyle(
                            color: SpecColors.success,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (!liveConfigured) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer
                        .withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Sandbox test checkout active. Pass --dart-define=PAYSTACK_PUBLIC_KEY=pk_... for live card/transfer processing.',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontSize: 12.5,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              SizedBox(
                height: 52,
                child: FilledButton.icon(
                  onPressed: _processing || widget.amountNgn <= 0
                      ? null
                      : () {
                          setState(() => _error = null);
                          if (liveConfigured) {
                            _openLiveWebView();
                          } else {
                            setState(() => _processing = true);
                            Navigator.pop(context);
                            widget.onPaymentSuccess(_txRef, 'PAYSTACK_SANDBOX');
                          }
                        },
                  icon: _processing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.lock_rounded, size: 18),
                  label: Text(
                    liveConfigured
                        ? 'Pay ${formatNgn(widget.amountNgn)} via Paystack'
                        : 'Confirm Test Payment • ${formatNgn(widget.amountNgn)}',
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.verified_user_rounded,
                    size: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Secured by Paystack • Card, Transfer & USSD',
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
