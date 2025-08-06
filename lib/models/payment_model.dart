class PaymentModel {
  final String id;
  final String userId;
  final String? examPaperId;
  final String type; // 'per_answer', 'package_10', 'package_50', 'monthly_subscription'
  final int amount;
  final String currency;
  final String status; // 'pending', 'completed', 'failed', 'cancelled'
  final String? transactionId;
  final String? paymentMethod; // 'cinetpay', 'stripe'
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;
  final DateTime? completedAt;

  PaymentModel({
    required this.id,
    required this.userId,
    this.examPaperId,
    required this.type,
    required this.amount,
    required this.currency,
    required this.status,
    this.transactionId,
    this.paymentMethod,
    this.metadata,
    required this.createdAt,
    this.completedAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) => PaymentModel(
        id: json['id'],
        userId: json['user_id'],
        examPaperId: json['exam_paper_id'],
        type: json['type'],
        amount: json['amount'],
        currency: json['currency'] ?? 'XAF',
        status: json['status'],
        transactionId: json['transaction_id'],
        paymentMethod: json['payment_method'],
        metadata: json['metadata'],
        createdAt: DateTime.parse(json['created_at']),
        completedAt: json['completed_at'] != null ? DateTime.parse(json['completed_at']) : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'exam_paper_id': examPaperId,
        'type': type,
        'amount': amount,
        'currency': currency,
        'status': status,
        'transaction_id': transactionId,
        'payment_method': paymentMethod,
        'metadata': metadata,
        'created_at': createdAt.toIso8601String(),
        'completed_at': completedAt?.toIso8601String(),
      };

  String get displayType {
    switch (type) {
      case 'per_answer':
        return 'Accès unique';
      case 'package_10':
        return 'Pack 10 épreuves';
      case 'package_50':
        return 'Pack 50 épreuves';
      case 'monthly_subscription':
        return 'Abonnement mensuel';
      default:
        return type;
    }
  }

  String get displayAmount => '$amount $currency';
}

class SubscriptionModel {
  final String id;
  final String userId;
  final String type; // 'monthly', 'annual'
  final String status; // 'active', 'expired', 'cancelled'
  final DateTime startDate;
  final DateTime endDate;
  final int remainingCredits;
  final Map<String, dynamic>? features;

  SubscriptionModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.remainingCredits,
    this.features,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) => SubscriptionModel(
        id: json['id'],
        userId: json['user_id'],
        type: json['type'],
        status: json['status'],
        startDate: DateTime.parse(json['start_date']),
        endDate: DateTime.parse(json['end_date']),
        remainingCredits: json['remaining_credits'] ?? 0,
        features: json['features'],
      );

  bool get isActive => status == 'active' && DateTime.now().isBefore(endDate);
  bool get hasCredits => remainingCredits > 0;
}

class UserCreditModel {
  final String userId;
  final int totalCredits;
  final int usedCredits;
  final int remainingCredits;
  final DateTime lastUpdated;

  UserCreditModel({
    required this.userId,
    required this.totalCredits,
    required this.usedCredits,
    required this.remainingCredits,
    required this.lastUpdated,
  });

  factory UserCreditModel.fromJson(Map<String, dynamic> json) => UserCreditModel(
        userId: json['user_id'],
        totalCredits: json['total_credits'] ?? 0,
        usedCredits: json['used_credits'] ?? 0,
        remainingCredits: json['remaining_credits'] ?? 0,
        lastUpdated: DateTime.parse(json['last_updated']),
      );

  bool get hasCredits => remainingCredits > 0;
}