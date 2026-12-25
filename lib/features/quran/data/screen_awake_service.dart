import 'package:flutter/services.dart';

/// Zero-dependency native keep-screen-awake controller used while reading the
/// Quran. Gracefully no-ops on platforms/tests where the channel is absent.
class ScreenAwakeService {
  const ScreenAwakeService();

  static const MethodChannel _channel = MethodChannel(
    'dev.istiqamati/screen_wakelock',
  );

  Future<void> setEnabled(bool enabled) async {
    try {
      await _channel.invokeMethod<void>(
        'setKeepScreenOn',
        <String, Object>{'enabled': enabled},
      );
    } on MissingPluginException {
      // Ignored in tests or desktop platforms.
    } on PlatformException {
      // Non-fatal UI preference.
    }
  }
}
