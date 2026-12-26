import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

enum SupportCurrency {
  ngn('NGN', '₦', 'Naira', 500),
  usd('USD', r'$', 'US Dollar', 1);

  const SupportCurrency(
    this.code,
    this.symbol,
    this.displayName,
    this.minAmount,
  );

  final String code;
  final String symbol;
  final String displayName;
  final int minAmount;

  String format(int amount) => '$symbol$amount';
}

class SupportTier {
  const SupportTier({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amountNgn,
    required this.amountUsd,
  });

  final String id;
  final String title;
  final String subtitle;
  final int amountNgn;
  final int amountUsd;

  int amountFor(SupportCurrency c) =>
      c == SupportCurrency.ngn ? amountNgn : amountUsd;
}

const List<SupportTier> kSupportTiers = [
  SupportTier(
    id: 'lamp_oil',
    title: 'Lamp Oil',
    subtitle: 'Helps keep Scripture games free for one child.',
    amountNgn: 1500,
    amountUsd: 2,
  ),
  SupportTier(
    id: 'watch_torch',
    title: "Watchman's Torch",
    subtitle: 'Supports new audio & local-language voiceovers.',
    amountNgn: 5000,
    amountUsd: 5,
  ),
  SupportTier(
    id: 'kingdom_builder',
    title: 'Kingdom Builder',
    subtitle: 'Equips classrooms & fellowships with offline packs.',
    amountNgn: 15000,
    amountUsd: 15,
  ),
];

enum SupportVerifyState { verified, pending, failed, unconfigured }

@immutable
class CheckoutInitResult {
  const CheckoutInitResult({
    required this.ok,
    this.authorizationUrl,
    this.reference,
    this.message,
  });

  final bool ok;
  final String? authorizationUrl;
  final String? reference;
  final String? message;
}

@immutable
class SupportVerifyResult {
  const SupportVerifyResult({
    required this.state,
    required this.message,
  });

  final SupportVerifyState state;
  final String message;
}

/// Secure support repository interface modeled after Wonder Junction's
/// server-verified checkout & callback verification flow.
abstract class SupportRepository {
  Future<CheckoutInitResult> initCheckout({
    required String tierId,
    required int amount,
    required SupportCurrency currency,
    String? email,
  });

  Future<SupportVerifyResult> verifyReference(String reference);
}

/// Paystack checkout & server-verified gift service modeled after Wonder Junction.
/// Zero secret keys live on the client; all initialization and verification go
/// through `https://pay.alivenigeria.org/api/paystack`.
class SecureSupportService implements SupportRepository {
  const SecureSupportService();

  static const String _backendEndpoint = String.fromEnvironment(
    'KEEPERS_SUPPORT_ENDPOINT',
    defaultValue: 'https://pay.alivenigeria.org/api/paystack',
  );

  static const String _callbackUrl = String.fromEnvironment(
    'KEEPERS_PAYSTACK_CALLBACK',
    defaultValue:
        'https://pay.alivenigeria.org/payment/return?app=keepers_of_the_kingdom',
  );

  static const String _verifiedRefsKey = 'keepers_verified_gift_refs';

  static String _generateReference() {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final rng = Random.secure();
    final hex = List.generate(
      4,
      (_) => rng.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join().toUpperCase();
    return 'KOTK-$ts-$hex';
  }

  @override
  Future<CheckoutInitResult> initCheckout({
    required String tierId,
    required int amount,
    required SupportCurrency currency,
    String? email,
  }) async {
    final reference = _generateReference();
    final donorEmail = (email != null && email.trim().contains('@'))
        ? email.trim()
        : 'app@alivenigeria.org';

    try {
      final res = await http
          .post(
            Uri.parse(_backendEndpoint),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'action': 'initialize_transaction',
              'app_id': 'keepers_of_the_kingdom',
              'reference': reference,
              'amount': amount * 100,
              'currency': currency.code,
              'email': donorEmail,
              'callback_url': _callbackUrl,
              'metadata': {
                'app': 'keepers_of_the_kingdom',
                'tier_id': tierId,
                'source': 'keepers_app',
              },
            }),
          )
          .timeout(const Duration(seconds: 20));

      final decoded = jsonDecode(res.body);
      if (decoded is! Map<String, dynamic>) {
        return const CheckoutInitResult(
          ok: false,
          message: 'Unexpected response from payment server.',
        );
      }

      final data = decoded['data'] is Map
          ? Map<String, dynamic>.from(decoded['data'] as Map)
          : decoded;
      final authUrl = (data['authorization_url'] ?? decoded['authorization_url'])
          ?.toString()
          .trim();
      final serverRef = (data['reference'] ?? decoded['reference'] ?? reference)
          .toString()
          .trim();

      if (res.statusCode >= 200 &&
          res.statusCode < 300 &&
          authUrl != null &&
          authUrl.isNotEmpty) {
        return CheckoutInitResult(
          ok: true,
          authorizationUrl: authUrl,
          reference: serverRef,
          message: 'Checkout opened. Return to verify your gift.',
        );
      }

      return CheckoutInitResult(
        ok: false,
        reference: serverRef,
        message: decoded['message']?.toString() ??
            'Could not start checkout right now. Please try again.',
      );
    } catch (_) {
      return const CheckoutInitResult(
        ok: false,
        message: 'Network timeout contacting payment server. Please try again.',
      );
    }
  }

  @override
  Future<SupportVerifyResult> verifyReference(String reference) async {
    final cleanRef = reference.trim();
    if (cleanRef.isEmpty) {
      return const SupportVerifyResult(
        state: SupportVerifyState.failed,
        message: 'Missing payment reference.',
      );
    }

    try {
      final res = await http
          .post(
            Uri.parse(_backendEndpoint),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'action': 'verify_transaction',
              'app_id': 'keepers_of_the_kingdom',
              'reference': cleanRef,
            }),
          )
          .timeout(const Duration(seconds: 20));

      final decoded = jsonDecode(res.body);
      if (decoded is! Map<String, dynamic>) {
        return const SupportVerifyResult(
          state: SupportVerifyState.pending,
          message: 'Awaiting server confirmation.',
        );
      }

      final data = decoded['data'] is Map
          ? Map<String, dynamic>.from(decoded['data'] as Map)
          : decoded;
      final txStatus =
          (data['status'] ?? decoded['status'] ?? '').toString().toLowerCase();

      if (txStatus == 'success' || txStatus == 'verified' || txStatus == 'completed') {
        try {
          final prefs = await SharedPreferences.getInstance();
          final existing = prefs.getStringList(_verifiedRefsKey) ?? <String>[];
          if (!existing.contains(cleanRef)) {
            await prefs.setStringList(_verifiedRefsKey, [...existing, cleanRef]);
          }
        } catch (_) {}
        return const SupportVerifyResult(
          state: SupportVerifyState.verified,
          message: 'Thank you! Your gift was verified and keeps the lamp lit.',
        );
      }

      if (txStatus == 'failed' || txStatus == 'abandoned') {
        return const SupportVerifyResult(
          state: SupportVerifyState.failed,
          message: 'Payment was not completed.',
        );
      }

      return const SupportVerifyResult(
        state: SupportVerifyState.pending,
        message: 'Still confirming payment with Paystack. Tap Check again shortly.',
      );
    } catch (_) {
      return const SupportVerifyResult(
        state: SupportVerifyState.pending,
        message: 'Could not reach server yet. Please check your connection and retry.',
      );
    }
  }
}

final supportRepositoryProvider = Provider<SupportRepository>((ref) {
  return const SecureSupportService();
});
