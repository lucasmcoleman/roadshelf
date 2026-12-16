import 'package:absorb/services/automotive_auth_service.dart';
import 'package:absorb/utils/app_platform.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('car auth publishes state only, retries failure and handles sign-out', () async {
    expect(AppPlatform.isAutomotive, isTrue,
        reason: 'Run with --dart-define=AUTOMOTIVE_BUILD=true');
    const channel = MethodChannel('io.github.lucasmcoleman.absorbautomotive/auth');
    final calls = <MethodCall>[];
    var failNext = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (failNext) {
        failNext = false;
        throw PlatformException(code: 'not-ready');
      }
      return null;
    });

    await AutomotiveAuthService.publish(false);
    await AutomotiveAuthService.publish(false); // Failed publication must retry.
    await AutomotiveAuthService.publish(false); // A successful duplicate is quiet.
    await AutomotiveAuthService.publish(true);
    await AutomotiveAuthService.publish(false);
    await AutomotiveAuthService.publish(false, force: true); // New native engine.
    await Future.wait([
      AutomotiveAuthService.publish(true),
      AutomotiveAuthService.publish(false),
    ]); // Provider transitions retain order during simultaneous init callbacks.

    expect(calls.length, 7);
    expect(calls.map((c) => (c.arguments as Map)['authenticated']),
        [false, false, true, false, false, true, false]);
    for (final call in calls) {
      expect(call.method, 'setAuthenticated');
      expect((call.arguments as Map).keys.toSet(), {'authenticated', 'message'});
    }
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });
}
