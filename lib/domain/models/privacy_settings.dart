import 'package:flutter/foundation.dart';

@immutable
class PrivacySettings {
  // Visibility Settings
  final bool showProfile;
  final bool showPhotos;
  final bool incognitoMode;

  // Chat Privacy
  final bool hidePhoneNumber;
  final bool hideOnlineStatus;
  final bool hideReadReceipts;
  final bool hideTypingIndicator;
  final bool screenshotAlerts;
  final bool disappearingMessages;
  final bool blurPhotosForNonMatches;

  // Gender Preferences
  final bool enableGenderLock;

  // Safety & Protection
  final bool nightSafetyMode; // 1AM - 6AM new matches can't message
  final String emergencySafeWord; // Default "heartlink sos"

  // Trust Status
  final String trustBadgeLevel; // "LOW TRUST", "MODERATE", "HIGH TRUST", "VERIFIED"

  const PrivacySettings({
    this.showProfile = true,
    this.showPhotos = true,
    this.incognitoMode = false,
    this.hidePhoneNumber = true,
    this.hideOnlineStatus = false,
    this.hideReadReceipts = false,
    this.hideTypingIndicator = false,
    this.screenshotAlerts = true,
    this.disappearingMessages = false,
    this.blurPhotosForNonMatches = true,
    this.enableGenderLock = false,
    this.nightSafetyMode = true,
    this.emergencySafeWord = 'heartlink sos',
    this.trustBadgeLevel = 'VERIFIED',
  });

  PrivacySettings copyWith({
    bool? showProfile,
    bool? showPhotos,
    bool? incognitoMode,
    bool? hidePhoneNumber,
    bool? hideOnlineStatus,
    bool? hideReadReceipts,
    bool? hideTypingIndicator,
    bool? screenshotAlerts,
    bool? disappearingMessages,
    bool? blurPhotosForNonMatches,
    bool? enableGenderLock,
    bool? nightSafetyMode,
    String? emergencySafeWord,
    String? trustBadgeLevel,
  }) {
    return PrivacySettings(
      showProfile: showProfile ?? this.showProfile,
      showPhotos: showPhotos ?? this.showPhotos,
      incognitoMode: incognitoMode ?? this.incognitoMode,
      hidePhoneNumber: hidePhoneNumber ?? this.hidePhoneNumber,
      hideOnlineStatus: hideOnlineStatus ?? this.hideOnlineStatus,
      hideReadReceipts: hideReadReceipts ?? this.hideReadReceipts,
      hideTypingIndicator: hideTypingIndicator ?? this.hideTypingIndicator,
      screenshotAlerts: screenshotAlerts ?? this.screenshotAlerts,
      disappearingMessages: disappearingMessages ?? this.disappearingMessages,
      blurPhotosForNonMatches: blurPhotosForNonMatches ?? this.blurPhotosForNonMatches,
      enableGenderLock: enableGenderLock ?? this.enableGenderLock,
      nightSafetyMode: nightSafetyMode ?? this.nightSafetyMode,
      emergencySafeWord: emergencySafeWord ?? this.emergencySafeWord,
      trustBadgeLevel: trustBadgeLevel ?? this.trustBadgeLevel,
    );
  }
}
