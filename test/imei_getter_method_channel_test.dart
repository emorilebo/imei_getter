import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:imei_getter/imei_getter_method_channel.dart';
import 'package:imei_getter/imei_getter_types.dart';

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
            return {'id': 'test-device-id', 'type': 'IMEI'};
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

    test('getDeviceIdentifier returns ID from map', () async {
      expect(await platform.getDeviceIdentifier(), 'test-device-id');
    });

    test('getDeviceIdentifierWithInfo returns correct object', () async {
      final info = await platform.getDeviceIdentifierWithInfo();
      expect(info?.id, 'test-device-id');
      expect(info?.type, DeviceIdentifierType.imei);
    });

    test('hasPermission', () async {
      expect(await platform.hasPermission(), true);
    });

    test('requestPermission', () async {
      await expectLater(platform.requestPermission(), completes);
    });
  });
}
