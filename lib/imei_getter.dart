export 'imei_getter_types.dart';
import 'imei_getter_types.dart';
import 'imei_getter_platform_interface.dart';

/// A Flutter plugin to get device identifiers (IMEI on older Android,
/// ANDROID_ID on newer Android, identifierForVendor on iOS) with proper
/// permission handling.
class ImeiGetter {
  ImeiGetter._();

  /// The platform interface instance.
  static ImeiGetterPlatform get platform => ImeiGetterPlatform.instance;

  /// Gets the device identifier.
  ///
  /// Returns:
  /// - **Android (API < 29)**: IMEI if permission granted, otherwise ANDROID_ID
  /// - **Android (API 29+)**: ANDROID_ID (IMEI not accessible)
  /// - **iOS**: identifierForVendor.uuidString
  ///
  /// Returns `null` if identifier cannot be retrieved.
  static Future<String?> getDeviceIdentifier() async {
    final info = await platform.getDeviceIdentifierWithInfo();
    return info?.id;
  }

  /// Gets the device identifier with additional type information.
  ///
  /// Returns a [DeviceIdentifier] object containing the ID and its type
  /// (IMEI, ANDROID_ID, or IDFV), or `null` if retrieval fails.
  static Future<DeviceIdentifier?> getDeviceIdentifierWithInfo() {
    return platform.getDeviceIdentifierWithInfo();
  }

  /// Checks if READ_PHONE_STATE permission is granted (Android only).
  ///
  /// Returns:
  /// - `true` on iOS (no permission needed)
  /// - `true` on Android 10+ (uses ANDROID_ID, no permission needed)
  /// - `true/false` on Android < 10 based on permission status
  static Future<bool> hasPermission() {
    return platform.hasPermission();
  }

  /// Requests READ_PHONE_STATE permission (Android only).
  ///
  /// - No-op on iOS
  /// - No-op on Android 10+ (uses ANDROID_ID, no permission needed)
  /// - Shows permission dialog on Android < 10
  static Future<void> requestPermission() {
    return platform.requestPermission();
  }
}

