import 'package:flutter_test/flutter_test.dart';
import 'package:zuwa_casino_app/features/lobby/data/wallet_models.dart';
import 'package:zuwa_casino_app/features/wallet/data/redeem_models.dart';

void main() {
  group('BreezeCustomerStatus', () {
    test('is ready only when it exists AND succeeded', () {
      // Verbatim from GET /breeze/customer/status.
      final ready = BreezeCustomerStatus.fromJson({
        'data': {'exists': true, 'status': 'succeeded'},
      });
      expect(ready.isReady, isTrue);

      // A pending profile must not unlock cash-out.
      final pending = BreezeCustomerStatus.fromJson({
        'data': {'exists': true, 'status': 'pending'},
      });
      expect(pending.isReady, isFalse);

      final missing = BreezeCustomerStatus.fromJson({
        'data': {'exists': false, 'status': 'succeeded'},
      });
      expect(missing.isReady, isFalse);

      expect(BreezeCustomerStatus.none.isReady, isFalse);
    });
  });

  group('payoutPageUrlFrom', () {
    test('reads the hosted page url', () {
      expect(
        payoutPageUrlFrom({
          'data': {'payoutPageUrl': 'https://pay.example/abc'},
        }),
        'https://pay.example/abc',
      );
    });

    test('returns null when the backend supplies none', () {
      expect(payoutPageUrlFrom({'data': {}}), isNull);
      expect(payoutPageUrlFrom({'data': {'payoutPageUrl': ''}}), isNull);
      expect(payoutPageUrlFrom({'success': true}), isNull);
    });
  });

  group('hasActivePayout', () {
    test('blocks only while created or pending', () {
      bool active(String status) => hasActivePayout({
            'data': [
              {'id': '1', 'status': status},
            ],
          });

      // Still awaiting a decision → blocks a new request.
      expect(active('pending'), isTrue);
      expect(active('CREATED'), isTrue);

      // Decided, either way → the player may request another.
      expect(active('processing'), isFalse);
      expect(active('canceled'), isFalse);
      expect(active('paid'), isFalse);
    });

    test('handles an empty or absent list', () {
      expect(hasActivePayout({'data': []}), isFalse);
      expect(hasActivePayout({'success': true}), isFalse);
    });
  });

  group('withdrawable balance', () {
    test('is read off wallet-balance and is separate from sweep', () {
      // Only game-won coins are redeemable, so withdrawable <= sweep.
      final balance = WalletBalance.fromJson({
        'data': {
          'gold': '0.00',
          'sweep': '78.00',
          'withdrawable_balance': '12.50',
        },
      });

      expect(balance.sweep, '78.00');
      expect(balance.withdrawable, '12.50');
      expect(balance.withdrawableAmount, 12.5);
      // Below the 100 SC floor, so cash-out stays locked.
      expect(balance.withdrawableAmount >= kMinRedeemableSc, isFalse);
    });

    test('defaults to zero when the field is absent', () {
      final balance = WalletBalance.fromJson({
        'data': {'gold': '1.00', 'sweep': '2.00'},
      });
      expect(balance.withdrawableAmount, 0);
    });
  });

  group('PrizeoutSession', () {
    test('parses the SDK session — note there is no plain URL', () {
      final session = PrizeoutSession.fromJson({
        'data': {
          'sessionId': '7cf14458-7387-49de-ae2e-50df9b16a8fe',
          'partnerId': '764592b2-3160-44f7-9583-757d740b7227',
          'env': 'sandbox',
          'widgetSdkUrl':
              'https://widget.prizeout.com/prizeout-publisher-sdk.js',
        },
      });

      expect(session.sessionId, startsWith('7cf14458'));
      expect(session.env, 'sandbox');
      expect(session.widgetSdkUrl, endsWith('.js'));
    });
  });
}
