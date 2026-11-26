import 'package:flutter/foundation.dart';
import '../../domain/models/privacy_settings.dart';

class PrivacyProvider extends ChangeNotifier {
  PrivacySettings _settings = const PrivacySettings();

  PrivacySettings get settings => _settings;

  // Visibility toggles
  void setShowProfile(bool value) {
    if (_settings.showProfile == value) return;
    _settings = _settings.copyWith(showProfile: value);
    notifyListeners();
  }

  void setShowPhotos(bool value) {
    if (_settings.showPhotos == value) return;
    _settings = _settings.copyWith(showPhotos: value);
    notifyListeners();
  }

  void setIncognitoMode(bool value) {
    if (_settings.incognitoMode == value) return;
    _settings = _settings.copyWith(incognitoMode: value);
    notifyListeners();
  }

  // Chat privacy toggles
  void setHidePhoneNumber(bool value) {
    if (_settings.hidePhoneNumber == value) return;
    _settings = _settings.copyWith(hidePhoneNumber: value);
    notifyListeners();
  }

  void setHideOnlineStatus(bool value) {
    if (_settings.hideOnlineStatus == value) return;
    _settings = _settings.copyWith(hideOnlineStatus: value);
    notifyListeners();
  }

  void setHideReadReceipts(bool value) {
    if (_settings.hideReadReceipts == value) return;
    _settings = _settings.copyWith(hideReadReceipts: value);
    notifyListeners();
  }

  void setHideTypingIndicator(bool value) {
    if (_settings.hideTypingIndicator == value) return;
    _settings = _settings.copyWith(hideTypingIndicator: value);
    notifyListeners();
  }

  void setScreenshotAlerts(bool value) {
    if (_settings.screenshotAlerts == value) return;
    _settings = _settings.copyWith(screenshotAlerts: value);
    notifyListeners();
  }

  void setDisappearingMessages(bool value) {
    if (_settings.disappearingMessages == value) return;
    _settings = _settings.copyWith(disappearingMessages: value);
    notifyListeners();
  }

  void setBlurPhotosForNonMatches(bool value) {
    if (_settings.blurPhotosForNonMatches == value) return;
    _settings = _settings.copyWith(blurPhotosForNonMatches: value);
    notifyListeners();
  }

  // Gender preferences
  void setEnableGenderLock(bool value) {
    if (_settings.enableGenderLock == value) return;
    _settings = _settings.copyWith(enableGenderLock: value);
    notifyListeners();
  }

  // Safety & Protection
  void setNightSafetyMode(bool value) {
    if (_settings.nightSafetyMode == value) return;
    _settings = _settings.copyWith(nightSafetyMode: value);
    notifyListeners();
  }

  void setEmergencySafeWord(String value) {
    if (_settings.emergencySafeWord == value) return;
    _settings = _settings.copyWith(emergencySafeWord: value);
    notifyListeners();
  }

  void setTrustBadgeLevel(String value) {
    if (_settings.trustBadgeLevel == value) return;
    _settings = _settings.copyWith(trustBadgeLevel: value);
    notifyListeners();
  }
}
