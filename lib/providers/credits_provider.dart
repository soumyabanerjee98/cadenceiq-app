import 'dart:io';

import 'package:cadenceiq/core/constants/route_paths.dart';
import 'package:cadenceiq/core/navigation/app_router.dart';
import 'package:cadenceiq/core/network/dio.dart';
import 'package:cadenceiq/models/ai_credits.dart';
import 'package:cadenceiq/services/repo/credits_repo.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:go_router/go_router.dart';

class CreditsProvider extends ChangeNotifier {
  CreditsProvider({CreditsRepository? repository})
    : _repository = repository ?? CreditsRepository();

  final CreditsRepository _repository;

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
    final raw = response['aiCreditBalance'];
    if (raw is num) {
      setBalance(raw.toInt());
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

  Future<bool> pollBalanceAfterCheckout({
    int attempts = 15,
    Duration interval = const Duration(seconds: 2),
  }) async {
    final initial = _balance;
    for (var i = 0; i < attempts; i++) {
      await Future<void>.delayed(interval);
      await refreshBalance();
      if (_balance > initial) {
        return true;
      }
    }
    await refreshBalance();
    return _balance > initial;
  }

  Future<bool> purchasePack(String packId) async {
    _isPurchasing = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await _repository.startCheckout(packId: packId);
      if (res.response == null) {
        _errorMessage = res.error?.errorMessage ?? 'Checkout failed';
        return false;
      }
      final checkoutUrl = res.response['checkoutUrl'] as String?;
      final testMode = res.response['testMode'] as bool? ?? false;
      bool success = false;
      if (testMode == true) {
        success = true;
      } else {
        if (checkoutUrl == null || checkoutUrl.isEmpty) {
        _errorMessage = 'Invalid checkout URL';
          return false;
        }
        final link = await FlutterWebAuth2.authenticate(
          url: checkoutUrl,
          callbackUrlScheme: Platform.isAndroid ? 'cadenceiq' : 'https',
        );
        final uri = Uri.parse(link);
        success = uri.queryParameters['success'] != 'false';
      }
      
      if (success) {
        await pollBalanceAfterCheckout();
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