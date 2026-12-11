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
        message:
            data['message']?.toString() ?? 'Insufficient AI credits',
        balance: (data['balance'] as num?)?.toInt() ?? 0,
        required: (data['required'] as num?)?.toInt() ?? 0,
      );
    }
    return const InsufficientCreditsError(
      message: 'Insufficient AI credits',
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

/// Default AI credit costs (server env may override).
abstract final class AiCreditCosts {
  static const coachInsight = 10;
  static const dailyInsight = 5;
  static const summaryInsight = 15;
}