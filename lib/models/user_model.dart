class UserModel {
  final String id;
  final String? email;
  final String? phone;
  final String? fullName;
  final String? avatarUrl;
  final String? educationLevel;
  final String? specialty;
  final String systemPreference;
  final String subscriptionType;
  final DateTime? subscriptionExpiresAt;
  final int credits;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    this.email,
    this.phone,
    this.fullName,
    this.avatarUrl,
    this.educationLevel,
    this.specialty,
    this.systemPreference = 'francophone',
    this.subscriptionType = 'free',
    this.subscriptionExpiresAt,
    this.credits = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      email: json['email'],
      phone: json['phone'],
      fullName: json['full_name'],
      avatarUrl: json['avatar_url'],
      educationLevel: json['education_level'],
      specialty: json['specialty'],
      systemPreference: json['system_preference'] ?? 'francophone',
      subscriptionType: json['subscription_type'] ?? 'free',
      subscriptionExpiresAt: json['subscription_expires_at'] != null
          ? DateTime.parse(json['subscription_expires_at'])
          : null,
      credits: json['credits'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'phone': phone,
      'full_name': fullName,
      'avatar_url': avatarUrl,
      'education_level': educationLevel,
      'specialty': specialty,
      'system_preference': systemPreference,
      'subscription_type': subscriptionType,
      'subscription_expires_at': subscriptionExpiresAt?.toIso8601String(),
      'credits': credits,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? email,
    String? phone,
    String? fullName,
    String? avatarUrl,
    String? educationLevel,
    String? specialty,
    String? systemPreference,
    String? subscriptionType,
    DateTime? subscriptionExpiresAt,
    int? credits,
  }) {
    return UserModel(
      id: id,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      educationLevel: educationLevel ?? this.educationLevel,
      specialty: specialty ?? this.specialty,
      systemPreference: systemPreference ?? this.systemPreference,
      subscriptionType: subscriptionType ?? this.subscriptionType,
      subscriptionExpiresAt: subscriptionExpiresAt ?? this.subscriptionExpiresAt,
      credits: credits ?? this.credits,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  bool get isPremium => subscriptionType != 'free';
  bool get hasUnlimitedAccess => subscriptionType == 'unlimited';
  bool get isSubscriptionActive => 
      subscriptionExpiresAt != null && 
      subscriptionExpiresAt!.isAfter(DateTime.now());
}