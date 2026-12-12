import 'package:cadenceiq/core/constants/route_paths.dart';
import 'package:cadenceiq/core/navigation/app_router.dart';
import 'package:cadenceiq/core/network/dio.dart';
import 'package:cadenceiq/models/credits.dart';
import 'package:cadenceiq/services/razorpay_checkout_service.dart';
import 'package:cadenceiq/services/repo/credits_repo.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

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

  int get balance => _balance;
  List<CreditPack> get packs => _packs;
  List<CreditPurchase> get purchases => _purchases;
  bool get isLoading => _isLoading;
  bool get isPurchasing => _isPurchasing;
  String? get errorMessage => _errorMessage;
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

  Future<bool> _pollBalanceAfterCheckout({
    required int initialBalance,
    int attempts = 5,
    Duration interval = const Duration(seconds: 2),
  }) async {
    for (var i = 0; i < attempts; i++) {
      await Future<void>.delayed(interval);
      await refreshBalance();
      if (_balance > initialBalance) {
        return true;
      }
    }
    await refreshBalance();
    return _balance > initialBalance;
  }

  Future<bool> purchasePack(
    String packId, {
    required String prefillEmail,
  }) async {
    _isPurchasing = true;
    _errorMessage = null;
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
          );
          final verifyRes = await _repository.verifyPayment(
            purchaseId: checkout.purchaseId,
            razorpayOrderId:
                payment.orderId ?? checkout.razorpayOrderId,
            razorpayPaymentId: payment.paymentId ?? '',
            razorpaySignature: payment.signature ?? '',
          );
          if (verifyRes.response != null) {
            final verify = CreditVerifyResult.fromJson(
              verifyRes.response as Map<String, dynamic>,
            );
            success = verify.fulfilled;
            if (!success) {
              _errorMessage = 'Payment could not be confirmed';
            }
          } else {
            _errorMessage =
                verifyRes.error?.errorMessage ??
                'Payment verification failed';
            success = await _pollBalanceAfterCheckout(
              initialBalance: balanceBefore,
            );
            if (success) {
              _errorMessage = null;
            }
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

      rootNavigatorKey.currentContext?.push(
        '${RoutePaths.creditsResult}?success=$success',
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
  }
}