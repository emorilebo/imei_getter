import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:imei_getter/imei_getter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ImeiGetter', () {
    const MethodChannel channel = MethodChannel('imei_getter');

    setUp(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('getDeviceIdentifierWithInfo returns device info on success', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        if (methodCall.method == 'getDeviceIdentifier') {
          return {'id': 'test-device-id-12345', 'type': 'IMEI'};
        }
        return null;
      });

      final info = await ImeiGetter.getDeviceIdentifierWithInfo();
      expect(info?.id, equals('test-device-id-12345'));
      expect(info?.type, equals(DeviceIdentifierType.imei));
    });

    test('getDeviceIdentifier returns identifier on success (backward compatibility)', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        if (methodCall.method == 'getDeviceIdentifier') {
          return {'id': 'test-device-id-12345', 'type': 'ANDROID_ID'};
        }
        return null;
      });

      final identifier = await ImeiGetter.getDeviceIdentifier();
      expect(identifier, equals('test-device-id-12345'));
    });

    test('getDeviceIdentifierWithInfo returns null on PlatformException', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        if (methodCall.method == 'getDeviceIdentifier') {
          throw PlatformException(
            code: 'ERROR',
            message: 'Failed to get identifier',
          );
        }
        return null;
      });

      final info = await ImeiGetter.getDeviceIdentifierWithInfo();
      expect(info, isNull);
    });

    test('getDeviceIdentifierWithInfo returns null on generic exception', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        if (methodCall.method == 'getDeviceIdentifier') {
          throw Exception('Unexpected error');
        }
        return null;
      });

      final info = await ImeiGetter.getDeviceIdentifierWithInfo();
      expect(info, isNull);
    });

    test('hasPermission returns true when permission is granted', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        if (methodCall.method == 'hasPermission') {
          return true;
        }
        return null;
      });

      final hasPermission = await ImeiGetter.hasPermission();
      expect(hasPermission, isTrue);
    });

    test('hasPermission returns false when permission is denied', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        if (methodCall.method == 'hasPermission') {
          return false;
        }
        return null;
      });

      final hasPermission = await ImeiGetter.hasPermission();
      expect(hasPermission, isFalse);
    });

    test('hasPermission returns true when method returns null (iOS/Android 10+)', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        if (methodCall.method == 'hasPermission') {
          return null;
        }
        return null;
      });

      final hasPermission = await ImeiGetter.hasPermission();
      expect(hasPermission, isTrue);
    });

    test('hasPermission returns false on PlatformException', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        if (methodCall.method == 'hasPermission') {
          throw PlatformException(
            code: 'ERROR',
            message: 'Failed to check permission',
          );
        }
        return null;
      });

      final hasPermission = await ImeiGetter.hasPermission();
      expect(hasPermission, isFalse);
    });

    test('requestPermission succeeds', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        if (methodCall.method == 'requestPermission') {
          return null;
        }
        return null;
      });

      await expectLater(
        ImeiGetter.requestPermission(),
        completes,
      );
    });

    test('requestPermission throws on PlatformException', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        if (methodCall.method == 'requestPermission') {
          throw PlatformException(
            code: 'ERROR',
            message: 'Failed to request permission',
          );
        }
        return null;
      });

      await expectLater(
        ImeiGetter.requestPermission(),
        throwsA(isA<PlatformException>()),
      );
    });

    test('requestPermission throws on generic exception', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        if (methodCall.method == 'requestPermission') {
          throw Exception('Unexpected error');
        }
        return null;
      });

      await expectLater(
        ImeiGetter.requestPermission(),
        throwsA(isA<Exception>()),
      );
    });
  });
}


