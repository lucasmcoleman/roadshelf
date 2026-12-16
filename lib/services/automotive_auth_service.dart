import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../utils/app_platform.dart';

/// Sends only authentication state to the native car media host. Credentials
/// remain in the existing account service and never cross this channel.
abstract final class AutomotiveAuthService {
  static const _channel =
      MethodChannel('io.github.lucasmcoleman.absorbautomotive/auth');
  static bool? _published;
  static Future<void> _pending = Future<void>.value();

  static Future<void> publish(bool authenticated, {bool force = false}) {
    if (!AppPlatform.isAutomotive) return Future<void>.value();
    // Login completion and post-service initialization can race. Preserve the
    // provider's transition order even while an earlier native call is pending.
    _pending = _pending.then((_) => _publish(authenticated, force: force));
    return _pending;
  }

  static Future<void> _publish(bool authenticated, {required bool force}) async {
    if (!force && _published == authenticated) return;
    try {
      await _channel.invokeMethod<void>('setAuthenticated', {
        'authenticated': authenticated,
        'message': 'Sign in to your Audiobookshelf server while parked.',
      });
      _published = authenticated;
    } on PlatformException {
      debugPrint('[Automotive] Auth state publication failed; retry on next update.');
    } on MissingPluginException {
      // A cold media-service engine may still be registering plugins. The
      // explicit post-AudioService.init publication retries this safely.
      debugPrint('[Automotive] Native auth channel is not ready yet.');
    }
  }
}
