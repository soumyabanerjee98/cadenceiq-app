import 'package:cadenceiq/models/credits.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CreditVerifyResult.fromJson', () {
    test('parses extended verify fields', () {
      final result = CreditVerifyResult.fromJson({
        'fulfilled': true,
        'duplicate': false,
        'credits': 100,
        'creditBalance': 150,
        'purchaseStatus': 'paid',
        'paidAt': '2025-12-12T10:00:00.000Z',
      });

      expect(result.fulfilled, isTrue);
      expect(result.duplicate, isFalse);
      expect(result.credits, 100);
      expect(result.creditBalance, 150);
      expect(result.purchaseStatus, 'paid');
      expect(result.paidAt, isNotNull);
    });

    test('parses legacy verify body without new fields', () {
      final result = CreditVerifyResult.fromJson({
        'fulfilled': true,
        'duplicate': true,
        'credits': 50,
      });

      expect(result.creditBalance, isNull);
      expect(result.purchaseStatus, isNull);
      expect(result.paidAt, isNull);
    });
  });

  group('isCreditVerifyFulfilled', () {
    test('true when fulfilled', () {
      expect(
        isCreditVerifyFulfilled(
          const CreditVerifyResult(
            fulfilled: true,
            duplicate: false,
            credits: 10,
          ),
        ),
        isTrue,
      );
    });

    test('true when duplicate', () {
      expect(
        isCreditVerifyFulfilled(
          const CreditVerifyResult(
            fulfilled: false,
            duplicate: true,
            credits: 10,
          ),
        ),
        isTrue,
      );
    });

    test('true when purchaseStatus is paid', () {
      expect(
        isCreditVerifyFulfilled(
          const CreditVerifyResult(
            fulfilled: false,
            duplicate: false,
            credits: 10,
            purchaseStatus: 'paid',
          ),
        ),
        isTrue,
      );
    });

    test('false when pending', () {
      expect(
        isCreditVerifyFulfilled(
          const CreditVerifyResult(
            fulfilled: false,
            duplicate: false,
            credits: 10,
            purchaseStatus: 'pending',
          ),
        ),
        isFalse,
      );
    });
  });

  group('creditsBalanceReflectsPurchase', () {
    test('detects expected increase', () {
      expect(
        creditsBalanceReflectsPurchase(
          balanceBefore: 50,
          currentBalance: 150,
          packCredits: 100,
        ),
        isTrue,
      );
    });

    test('false when balance unchanged', () {
      expect(
        creditsBalanceReflectsPurchase(
          balanceBefore: 50,
          currentBalance: 50,
          packCredits: 100,
        ),
        isFalse,
      );
    });
  });

  group('isCreditPurchasePaid', () {
    test('matches paid status', () {
      expect(
        isCreditPurchasePaid(
          CreditPurchase(
            id: 'a',
            credits: 10,
            amountMinor: 499,
            currency: 'inr',
            status: 'paid',
            createdAt: DateTime.utc(2025, 1, 1),
          ),
        ),
        isTrue,
      );
    });
  });
}