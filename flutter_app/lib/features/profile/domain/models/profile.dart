import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile.freezed.dart';
part 'profile.g.dart';

@freezed
class Profile with _$Profile {
  const factory Profile({
    required String id,
    required String displayName,
    String? avatarUrl,
    @Default('') String bio,
    @Default(false) bool isVerified,
    DateTime? livenessVerifiedAt,
    String? deviceFingerprint,
    @Default(false) bool isPaused,
    String? currentBleId,
    DateTime? bleRotatedAt,
    @Default('social') String mode,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Profile;

  factory Profile.fromJson(Map<String, dynamic> json) => _$ProfileFromJson(json);
}

@freezed
class NearbyUser with _$NearbyUser {
  const factory NearbyUser({
    required String id,
    required String displayName,
    String? avatarUrl,
    @Default('') String bio,
    @Default('social') String mode,
    String? currentBleId,
    int? rssi, // signal strength
    String? venueTage,
  }) = _NearbyUser;

  factory NearbyUser.fromJson(Map<String, dynamic> json) => _$NearbyUserFromJson(json);
}
