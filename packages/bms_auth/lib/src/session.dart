import 'package:bms_models/bms_models.dart';
import 'package:equatable/equatable.dart';

/// Authenticated session persisted in secure storage.
class Session extends Equatable {
  const Session({required this.user, required this.accessToken, required this.refreshToken, required this.expiresAt});

  factory Session.fromJson(Map<String, dynamic> json) => Session(
    user: AppUser.fromJson(json['user'] as Map<String, dynamic>),
    accessToken: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String,
    expiresAt: DateTime.parse(json['expiresAt'] as String),
  );

  final AppUser user;
  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;

  bool isExpired(DateTime now) => !now.isBefore(expiresAt);

  Map<String, dynamic> toJson() => {
    'user': user.toJson(),
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'expiresAt': expiresAt.toIso8601String(),
  };

  @override
  List<Object?> get props => [user, accessToken, refreshToken, expiresAt];
}

/// Result of requesting an OTP.
class OtpChallenge extends Equatable {
  const OtpChallenge({required this.phone, required this.length, required this.resendAfter, this.demoCode});
  final String phone;
  final int length;
  final Duration resendAfter;

  /// Only populated by the mock repository so dev builds can autofill
  /// ("Filled in for you · mock mode").
  final String? demoCode;

  @override
  List<Object?> get props => [phone, length, resendAfter, demoCode];
}
