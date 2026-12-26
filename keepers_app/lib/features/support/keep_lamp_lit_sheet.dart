import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/keeper_colors.dart';
import 'support_service.dart';

/// Non-blocking Kingdom-aligned CTA banner shown after the cinematic splash
/// and after stage completions.
class KeepLampLitBanner extends StatelessWidget {
  const KeepLampLitBanner({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: KeeperColors.nightBlue,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: KeeperColors.lampGold.withValues(alpha: 0.45),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => showKeepLampLitSheet(context),
        child: Padding(
          padding: EdgeInsets.all(compact ? 12 : 16),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: KeeperColors.ember.withValues(alpha: 0.2),
                  border: Border.all(
                    color: KeeperColors.lampGold.withValues(alpha: 0.6),
                  ),
                ),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: KeeperColors.lampGold,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Keep the Lamp Lit',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                        color: KeeperColors.creamGold,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Help keep Keepers of the Kingdom free & ad-free for families.',
                      style: TextStyle(
                        fontSize: 12,
                        color: KeeperColors.mist,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: KeeperColors.lampGold,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showKeepLampLitSheet(
  BuildContext context, {
  String? initialReference,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: KeeperColors.midnight,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => KeepLampLitSheet(initialReference: initialReference),
  );
}

class KeepLampLitSheet extends ConsumerStatefulWidget {
  const KeepLampLitSheet({super.key, this.initialReference});
  final String? initialReference;

  @override
  ConsumerState<KeepLampLitSheet> createState() => _KeepLampLitSheetState();
}

class _KeepLampLitSheetState extends ConsumerState<KeepLampLitSheet>
    with WidgetsBindingObserver {
  SupportCurrency _currency = SupportCurrency.ngn;
  SupportTier _selectedTier = kSupportTiers[0];
  bool _loading = false;
  String? _pendingReference;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.initialReference != null) {
      _pendingReference = widget.initialReference;
      _verifyRef(widget.initialReference!);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _pendingReference != null &&
        !_loading) {
      _verifyRef(_pendingReference!);
    }
  }

  Future<void> _verifyRef(String refCode) async {
    setState(() => _loading = true);
    final res = await ref
        .read(supportRepositoryProvider)
        .verifyReference(refCode);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _statusMessage = res.message;
      if (res.state == SupportVerifyState.verified ||
          res.state == SupportVerifyState.failed) {
        _pendingReference = null;
      }
    });
  }

  Future<void> _startCheckout() async {
    setState(() {
      _loading = true;
      _statusMessage = null;
    });
    final res = await ref.read(supportRepositoryProvider).initCheckout(
          tierId: _selectedTier.id,
          amount: _selectedTier.amountFor(_currency),
          currency: _currency,
        );
    if (!mounted) return;

    if (res.ok && res.authorizationUrl != null) {
      _pendingReference = res.reference;
      final uri = Uri.tryParse(res.authorizationUrl!);
      if (uri != null && await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }

    if (!mounted) return;
    setState(() {
      _loading = false;
      _statusMessage = res.message ??
          (res.ok
              ? 'Checkout ready (${res.reference})'
              : 'Could not start checkout.');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        24 +
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.local_fire_department_rounded,
                color: KeeperColors.lampGold,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Keep the Lamp Lit',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                    color: KeeperColors.creamGold,
                  ),
                ),
              ),
              SegmentedButton<SupportCurrency>(
                segments: const [
                  ButtonSegment(
                    value: SupportCurrency.ngn,
                    label: Text('NGN'),
                  ),
                  ButtonSegment(
                    value: SupportCurrency.usd,
                    label: Text('USD'),
                  ),
                ],
                selected: {_currency},
                onSelectionChanged: (s) =>
                    setState(() => _currency = s.first),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Every game and verse stays free by grace. Partner with us to fund voiceovers, classrooms, and new trials.',
            style: TextStyle(color: KeeperColors.mist, height: 1.35),
          ),
          const SizedBox(height: 16),
          ...kSupportTiers.map((tier) {
            final selected = tier.id == _selectedTier.id;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              color: selected ? KeeperColors.shieldTop : KeeperColors.nightBlue,
              child: ListTile(
                onTap: () => setState(() => _selectedTier = tier),
                leading: Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: KeeperColors.lampGold,
                ),
                title: Text(
                  tier.title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(tier.subtitle),
                trailing: Text(
                  _currency.format(tier.amountFor(_currency)),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: KeeperColors.lampGold,
                    fontSize: 16,
                  ),
                ),
              ),
            );
          }),
          if (_statusMessage != null) ...[
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: KeeperColors.nightBlue,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: KeeperColors.lampGold.withValues(alpha: 0.4),
                ),
              ),
              child: Text(
                _statusMessage!,
                style: const TextStyle(
                  color: KeeperColors.paleGold,
                  fontSize: 13,
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton.icon(
              onPressed: _loading ? null : _startCheckout,
              icon: const Icon(Icons.verified_user_rounded),
              label: Text(
                _loading
                    ? 'Connecting...'
                    : 'Give ${_currency.format(_selectedTier.amountFor(_currency))} Securely',
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
