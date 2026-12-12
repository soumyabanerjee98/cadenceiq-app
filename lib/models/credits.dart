/// Reads balance from API responses (profile, paid actions). Supports rollout fallback.
int? parseCreditBalance(Map<String, dynamic> json) {
  final raw = json['creditBalance'] ?? json['aiCreditBalance'];
  if (raw is num) return raw.toInt();
  return null;
}

class CreditCheckoutResult {
  const CreditCheckoutResult({
    required this.purchaseId,
    required this.razorpayOrderId,
    required this.amount,
    required this.currency,
    required this.keyId,
    required this.credits,
    this.devMode = false,
  });

  final String purchaseId;
  final String razorpayOrderId;
  final int amount;
  final String currency;
  final String keyId;
  final int credits;
  final bool devMode;

  factory CreditCheckoutResult.fromJson(Map<String, dynamic> json) {
    return CreditCheckoutResult(
      purchaseId: json['purchaseId'] as String,
      razorpayOrderId: json['razorpayOrderId'] as String? ?? '',
      amount: (json['amount'] as num).toInt(),
      currency: (json['currency'] as String?) ?? 'INR',
      keyId: json['keyId'] as String? ?? '',
      credits: (json['credits'] as num).toInt(),
      devMode: json['devMode'] as bool? ?? false,
    );
  }
}

/// Outcome of post-checkout confirmation (verify + optional polling).
enum PurchaseConfirmationOutcome {
  confirmed,
  pendingPaid,
  failed,
}

class CreditVerifyResult {
  const CreditVerifyResult({
    required this.fulfilled,
    required this.duplicate,
    required this.credits,
    this.creditBalance,
    this.purchaseStatus,
    this.paidAt,
  });

  final bool fulfilled;
  final bool duplicate;
  final int credits;
  final int? creditBalance;
  final String? purchaseStatus;
  final DateTime? paidAt;

  factory CreditVerifyResult.fromJson(Map<String, dynamic> json) {
    return CreditVerifyResult(
      fulfilled: json['fulfilled'] as bool? ?? false,
      duplicate: json['duplicate'] as bool? ?? false,
      credits: (json['credits'] as num?)?.toInt() ?? 0,
      creditBalance: parseCreditBalance(json),
      purchaseStatus: json['purchaseStatus'] as String?,
      paidAt: json['paidAt'] != null
          ? DateTime.tryParse(json['paidAt'] as String)
          : null,
    );
  }
}

/// Whether verify response indicates credits were granted.
bool isCreditVerifyFulfilled(CreditVerifyResult result) {
  if (result.fulfilled || result.duplicate) return true;
  return result.purchaseStatus == 'paid';
}

bool isCreditPurchasePaid(CreditPurchase purchase) => purchase.status == 'paid';

bool creditsBalanceReflectsPurchase({
  required int balanceBefore,
  required int currentBalance,
  required int packCredits,
}) =>
    currentBalance >= balanceBefore + packCredits;

class CreditPack {
  const CreditPack({
    required this.id,
    required this.label,
    required this.credits,
    required this.amountMinor,
    required this.currency,
  });

  final String id;
  final String label;
  final int credits;
  final int amountMinor;
  final String currency;

  factory CreditPack.fromJson(Map<String, dynamic> json) {
    return CreditPack(
      id: json['id'] as String,
      label: json['label'] as String,
      credits: (json['credits'] as num).toInt(),
      amountMinor: (json['amountMinor'] as num).toInt(),
      currency: (json['currency'] as String?)?.toLowerCase() ?? 'inr',
    );
  }

  String get formattedPrice {
    final major = amountMinor / 100;
    final symbol = switch (currency) {
      'inr' => '₹',
      'usd' => '\$',
      'eur' => '€',
      _ => '$currency ',
    };
    if (major == major.roundToDouble()) {
      return '$symbol${major.toInt()}';
    }
    return '$symbol${major.toStringAsFixed(2)}';
  }
}

class CreditPurchase {
  const CreditPurchase({
    required this.id,
    required this.credits,
    required this.amountMinor,
    required this.currency,
    required this.status,
    required this.createdAt,
    this.paidAt,
  });

  final String id;
  final int credits;
  final int amountMinor;
  final String currency;
  final String status;
  final DateTime createdAt;
  final DateTime? paidAt;

  factory CreditPurchase.fromJson(Map<String, dynamic> json) {
    return CreditPurchase(
      id: json['id'] as String,
      credits: (json['credits'] as num).toInt(),
      amountMinor: (json['amountMinor'] as num).toInt(),
      currency: (json['currency'] as String?)?.toLowerCase() ?? 'inr',
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      paidAt: json['paidAt'] != null
          ? DateTime.tryParse(json['paidAt'] as String)
          : null,
    );
  }
}

class InsufficientCreditsError implements Exception {
  const InsufficientCreditsError({
    required this.message,
    required this.balance,
    required this.required,
  });

  final String message;
  final int balance;
  final int required;

  factory InsufficientCreditsError.tryParse(DioExceptionLike response) {
    final data = response.data;
    if (data is Map<String, dynamic>) {
      return InsufficientCreditsError(
        message: data['message']?.toString() ?? 'Insufficient credits',
        balance: (data['balance'] as num?)?.toInt() ?? 0,
        required: (data['required'] as num?)?.toInt() ?? 0,
      );
    }
    return const InsufficientCreditsError(
      message: 'Insufficient credits',
      balance: 0,
      required: 0,
    );
  }

  @override
  String toString() => message;
}

/// Avoid importing dio in models — repos pass status + body.
class DioExceptionLike {
  const DioExceptionLike({this.statusCode, this.data});
  final int? statusCode;
  final dynamic data;
}

/// Default credit costs (server env may override).
abstract final class CreditCosts {
  static const goalCreate = 10;
  static const coachInsight = 10;
  static const dailyInsight = 5;
  static const summaryInsight = 15;
}