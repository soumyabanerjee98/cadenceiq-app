import 'package:cadenceiq/core/constants/route_paths.dart';
import 'package:cadenceiq/core/navigation/app_router.dart';
import 'package:cadenceiq/core/network/dio.dart';
import 'package:cadenceiq/models/credits.dart';
import 'package:cadenceiq/services/razorpay_checkout_service.dart';
import 'package:cadenceiq/services/repo/credits_repo.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class CreditsProvider extends ChangeNotifier {
  CreditsProvider({
    CreditsRepository? repository,
    RazorpayCheckoutService? razorpayCheckout,
  }) : _repository = repository ?? CreditsRepository(),
       _razorpayCheckout = razorpayCheckout ?? RazorpayCheckoutService();

  final CreditsRepository _repository;
  final RazorpayCheckoutService _razorpayCheckout;

  int _balance = 0;
  List<CreditPack> _packs = [];
  List<CreditPurchase> _purchases = [];
  bool _isLoading = false;
  bool _isPurchasing = false;
  String? _errorMessage;
  InsufficientCreditsError? _lastInsufficientCredits;
  bool _lastPurchasePendingSync = false;
  String? _lastConfirmedPurchaseId;
  int? _lastPackCreditsExpected;
  int? _balanceBeforeLastPurchase;

  int get balance => _balance;
  List<CreditPack> get packs => _packs;
  List<CreditPurchase> get purchases => _purchases;
  bool get isLoading => _isLoading;
  bool get isPurchasing => _isPurchasing;
  String? get errorMessage => _errorMessage;
  bool get lastPurchasePendingSync => _lastPurchasePendingSync;
  InsufficientCreditsError? get lastInsufficientCredits =>
      _lastInsufficientCredits;

  void setBalance(int value) {
    _balance = value;
    notifyListeners();
  }

  void applyBalanceFromResponse(Map<String, dynamic>? response) {
    if (response == null) return;
    final balance = parseCreditBalance(response);
    if (balance != null) {
      setBalance(balance);
    }
  }

  void clearInsufficientCredits() {
    _lastInsufficientCredits = null;
  }

  void clearLastPurchasePendingSync() {
    _lastPurchasePendingSync = false;
    notifyListeners();
  }

  void handleApiResponse(ApiResponse res) {
    if (res.insufficientCredits != null) {
      _lastInsufficientCredits = res.insufficientCredits;
      notifyListeners();
    }
  }

  Future<void> refreshBalance() async {
    final res = await _repository.getBalance();
    if (res.response != null) {
      final raw = res.response['balance'];
      if (raw is num) {
        setBalance(raw.toInt());
      }
    }
  }

  Future<void> loadPacks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    final res = await _repository.listPacks();
    if (res.response != null) {
      final list = res.response['packs'] as List? ?? [];
      _packs = list
          .map((e) => CreditPack.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      _errorMessage = res.error?.errorMessage;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadPurchases({int page = 1}) async {
    final res = await _repository.listPurchases(page: page);
    if (res.response != null) {
      final list = res.response['purchases'] as List? ?? [];
      _purchases = list
          .map((e) => CreditPurchase.fromJson(e as Map<String, dynamic>))
          .toList();
      notifyListeners();
    }
  }

  CreditPurchase? _purchaseById(String purchaseId) {
    for (final p in _purchases) {
      if (p.id == purchaseId) return p;
    }
    return null;
  }

  bool _isFulfillmentDetected({
    required int balanceBefore,
    required int packCredits,
    required String purchaseId,
  }) {
    if (creditsBalanceReflectsPurchase(
      balanceBefore: balanceBefore,
      currentBalance: _balance,
      packCredits: packCredits,
    )) {
      return true;
    }
    final purchase = _purchaseById(purchaseId);
    return purchase != null && isCreditPurchasePaid(purchase);
  }

  void _applyVerifyResult(CreditVerifyResult verify) {
    if (verify.creditBalance != null) {
      setBalance(verify.creditBalance!);
    }
  }

  /// Short poll after navigation to result (replication / stale read edge cases).
  Future<void> pollUntilBalanceReflectsLastPurchase({
    int attempts = 3,
    Duration interval = const Duration(seconds: 2),
  }) async {
    final purchaseId = _lastConfirmedPurchaseId;
    final packCredits = _lastPackCreditsExpected;
    final balanceBefore = _balanceBeforeLastPurchase;
    if (purchaseId == null ||
        packCredits == null ||
        balanceBefore == null) {
      await refreshBalance();
      return;
    }
    for (var i = 0; i < attempts; i++) {
      await refreshBalance();
      await loadPurchases();
      if (_isFulfillmentDetected(
        balanceBefore: balanceBefore,
        packCredits: packCredits,
        purchaseId: purchaseId,
      )) {
        return;
      }
      if (i < attempts - 1) {
        await Future<void>.delayed(interval);
      }
    }
  }

  Future<PurchaseConfirmationOutcome> _confirmPurchaseAfterRazorpaySuccess({
    required CreditCheckoutResult checkout,
    required PaymentSuccessResponse payment,
    required int balanceBefore,
  }) async {
    final orderId = payment.orderId ?? checkout.razorpayOrderId;
    final paymentId = payment.paymentId ?? '';
    final signature = payment.signature ?? '';

    const verifyAttempts = 5;
    var verifyDelay = const Duration(seconds: 1);

    for (var i = 0; i < verifyAttempts; i++) {
      if (i > 0) {
        await Future<void>.delayed(verifyDelay);
        verifyDelay = Duration(seconds: verifyDelay.inSeconds * 2);
      }

      final verifyRes = await _repository.verifyPayment(
        purchaseId: checkout.purchaseId,
        razorpayOrderId: orderId,
        razorpayPaymentId: paymentId,
        razorpaySignature: signature,
      );

      if (verifyRes.response != null) {
        final verify = CreditVerifyResult.fromJson(
          verifyRes.response as Map<String, dynamic>,
        );
        _applyVerifyResult(verify);
        if (verify.purchaseStatus == 'failed') {
          return PurchaseConfirmationOutcome.failed;
        }
        if (isCreditVerifyFulfilled(verify)) {
          return PurchaseConfirmationOutcome.confirmed;
        }
      }
    }

    const pollDelays = <Duration>[
      Duration(seconds: 2),
      Duration(seconds: 4),
      Duration(seconds: 8),
      Duration(seconds: 16),
    ];

    for (final delay in pollDelays) {
      await Future<void>.delayed(delay);
      await refreshBalance();
      if (_isFulfillmentDetected(
        balanceBefore: balanceBefore,
        packCredits: checkout.credits,
        purchaseId: checkout.purchaseId,
      )) {
        return PurchaseConfirmationOutcome.confirmed;
      }
      await loadPurchases();
      if (_isFulfillmentDetected(
        balanceBefore: balanceBefore,
        packCredits: checkout.credits,
        purchaseId: checkout.purchaseId,
      )) {
        return PurchaseConfirmationOutcome.confirmed;
      }
    }

    return PurchaseConfirmationOutcome.pendingPaid;
  }

  Future<bool> purchasePack(
    String packId, {
    required String prefillEmail,
    required Brightness brightness,
  }) async {
    _isPurchasing = true;
    _errorMessage = null;
    _lastPurchasePendingSync = false;
    _lastConfirmedPurchaseId = null;
    _lastPackCreditsExpected = null;
    _balanceBeforeLastPurchase = null;
    notifyListeners();
    var success = false;
    final balanceBefore = _balance;
    try {
      final res = await _repository.startCheckout(packId: packId);
      if (res.response == null) {
        _errorMessage = res.error?.errorMessage ?? 'Checkout failed';
        return false;
      }
      final checkout = CreditCheckoutResult.fromJson(
        res.response as Map<String, dynamic>,
      );

      if (checkout.devMode) {
        await refreshBalance();
        await loadPurchases();
        success = true;
      } else {
        if (checkout.keyId.isEmpty || checkout.razorpayOrderId.isEmpty) {
          _errorMessage = 'Invalid checkout session';
          return false;
        }
        try {
          final payment = await _razorpayCheckout.openCheckout(
            checkout: checkout,
            prefillEmail: prefillEmail,
            brightness: brightness,
          );
          final outcome = await _confirmPurchaseAfterRazorpaySuccess(
            checkout: checkout,
            payment: payment,
            balanceBefore: balanceBefore,
          );

          switch (outcome) {
            case PurchaseConfirmationOutcome.confirmed:
              success = true;
              _errorMessage = null;
            case PurchaseConfirmationOutcome.pendingPaid:
              success = true;
              _lastPurchasePendingSync = true;
              _errorMessage = null;
            case PurchaseConfirmationOutcome.failed:
              success = false;
              _errorMessage = 'Payment could not be confirmed';
          }

          if (success) {
            _lastConfirmedPurchaseId = checkout.purchaseId;
            _lastPackCreditsExpected = checkout.credits;
            _balanceBeforeLastPurchase = balanceBefore;
          }
        } on RazorpayCheckoutCancelled {
          success = false;
          _errorMessage = null;
        } on RazorpayCheckoutException catch (e) {
          _errorMessage = e.message;
          success = false;
        }
      }

      if (success) {
        await refreshBalance();
        await loadPurchases();
      }

      final pending = _lastPurchasePendingSync;
      rootNavigatorKey.currentContext?.push(
        '${RoutePaths.creditsResult}?success=$success&pending=$pending',
      );
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isPurchasing = false;
      notifyListeners();
    }
  }

  void reset() {
    _balance = 0;
    _packs = [];
    _purchases = [];
    _isLoading = false;
    _isPurchasing = false;
    _errorMessage = null;
    _lastInsufficientCredits = null;
    _lastPurchasePendingSync = false;
    _lastConfirmedPurchaseId = null;
    _lastPackCreditsExpected = null;
    _balanceBeforeLastPurchase = null;
  }
}