import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'imei_getter_types.dart';
import 'imei_getter_platform_interface.dart';

/// An implementation of [ImeiGetterPlatform] that uses method channels.
class MethodChannelImeiGetter extends ImeiGetterPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('imei_getter');

  @override
  Future<DeviceIdentifier?> getDeviceIdentifierWithInfo() async {
    try {
      final Map<Object?, Object?>? result = await methodChannel.invokeMapMethod<Object?, Object?>('getDeviceIdentifier');
      
      if (result == null) {
        return null;
      }
      
      final String? id = result['id'] as String?;
      final String typeString = result['type'] as String? ?? 'unknown';
      
      DeviceIdentifierType type;
      switch (typeString) {
        case 'IMEI':
          type = DeviceIdentifierType.imei;
          break;
        case 'ANDROID_ID':
          type = DeviceIdentifierType.androidId;
          break;
        case 'IDFV':
          type = DeviceIdentifierType.idfv;
          break;
        default:
          type = DeviceIdentifierType.unknown;
      }
      
      return DeviceIdentifier(id, type);
    } on PlatformException catch (e) {
      debugPrint('MethodChannelImeiGetter: Error getting device identifier: ${e.message}');
      return null;
    } catch (e) {
      debugPrint('MethodChannelImeiGetter: Unexpected error getting device identifier: $e');
      return null;
    }
  }

  @override
  Future<String?> getDeviceIdentifier() async {
      final  info = await getDeviceIdentifierWithInfo();
      return info?.id;
  }

  @override
  Future<bool> hasPermission() async {
    try {
      final bool? hasPermission = await methodChannel.invokeMethod<bool>('hasPermission');
      return hasPermission ?? true; // Default to true for iOS/Android 10+
    } on PlatformException catch (e) {
      debugPrint('MethodChannelImeiGetter: Error checking permission: ${e.message}');
      return false;
    } catch (e) {
      debugPrint('MethodChannelImeiGetter: Unexpected error checking permission: $e');
      return false;
    }
  }

  @override
  Future<void> requestPermission() async {
    try {
      await methodChannel.invokeMethod('requestPermission');
    } on PlatformException catch (e) {
      debugPrint('MethodChannelImeiGetter: Error requesting permission: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('MethodChannelImeiGetter: Unexpected error requesting permission: $e');
      rethrow;
    }
  }
}
