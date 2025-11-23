import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:imei_getter/imei_getter_method_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MethodChannelImeiGetter', () {
    late MethodChannelImeiGetter platform;
    const MethodChannel channel = MethodChannel('imei_getter');

    setUp(() {
      platform = MethodChannelImeiGetter();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        switch (methodCall.method) {
          case 'getDeviceIdentifier':
            return 'test-device-id';
          case 'hasPermission':
            return true;
          case 'requestPermission':
            return null;
          default:
            return null;
        }
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('getDeviceIdentifier', () async {
      expect(await platform.getDeviceIdentifier(), 'test-device-id');
    });

    test('hasPermission', () async {
      expect(await platform.hasPermission(), true);
    });

    test('requestPermission', () async {
      await expectLater(platform.requestPermission(), completes);
    });
  });
}
