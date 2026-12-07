import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/services/crashlytics_service.dart';

/// Persists completion of the introduction for this installation.
@lazySingleton
class OnboardingIntroCompletion {
  const OnboardingIntroCompletion(this._preferences);

  static const _key = 'onboarding_complete_v1';
  final SharedPreferencesAsync _preferences;

  Future<bool> read() async {
    try {
      return await _preferences.getBool(_key) ?? false;
    } on Exception catch (error, stack) {
      unawaited(
        CrashlyticsService.recordHandledError(
          error,
          stack,
          reason: 'onboarding_flag_read_failed',
        ),
      );
      return false;
    }
  }

  Future<void> save() => _preferences.setBool(_key, true);
}
