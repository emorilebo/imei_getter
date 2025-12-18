# IMEI Getter Plugin

A robust Flutter plugin to retrieve unique device identifiers across Android and iOS platforms. It handles permission requests, Android API level differences, and iOS specifics to provide the most reliable identifier available.

![Flow Diagram](imei_getter_flow_diagram_1766033024201.png)

## Why is this important?

In mobile development, uniquely identifying a device is crucial for various use cases such as:
- **Fraud Prevention**: detecting multiple accounts created from the same device.
- **Licensing**: binding a software license to a specific device.
- **Analytics**: tracking unique installs and user retention.

However, accessing hardware identifiers like IMEI has become increasingly restricted due to privacy changes in modern OS versions (Android 10+, iOS). This plugin abstracts away the complexity of checking API levels and permissions, providing a seamless fallback mechanism to ensure you always get a valid identifier.

## Features

-   **Smart Fallback**: Automatically tries to get IMEI (on older Android), falls back to `ANDROID_ID` on newer Android, and uses `identifierForVendor` on iOS.
-   **Detailed Info**: Returns not just the ID but also its type (`IMEI`, `ANDROID_ID`, `IDFV`) so you know what you are working with.
-   **Tablet Support**: Safely handles devices without telephony features (tablets) by falling back to `ANDROID_ID` instead of crashing.
-   **Permission Handling**: Built-in methods to check and request `READ_PHONE_STATE` permission on Android.

## Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  imei_getter: ^0.3.0
```

## Usage

### Import the package

```dart
import 'package:imei_getter/imei_getter.dart';
```

### Get Device Identifier (Simple)

```dart
String? id = await ImeiGetter.getDeviceIdentifier();
print('Device ID: $id');
```

### Get Device Identifier with Type Info (Recommended)

```dart
DeviceIdentifier? data = await ImeiGetter.getDeviceIdentifierWithInfo();
if (data != null) {
  print('ID: ${data.id}');
  print('Type: ${data.type}'); // DeviceIdentifierType.imei, .androidId, or .idfv
}
```

### Handle Permissions (Android)

```dart
// Check if permission is granted
bool hasPermission = await ImeiGetter.hasPermission();

if (!hasPermission) {
    // Request permission
    await ImeiGetter.requestPermission();
}
```

## Platform Specifics

| Platform | Identifier Returned | Notes |
|----------|---------------------|-------|
| **Android < 10** | **IMEI** (Primary) or **ANDROID_ID** (Fallback) | Requires `READ_PHONE_STATE` permission for IMEI. |
| **Android 10+** | **ANDROID_ID** | IMEI access is restricted by OS. No permission needed. |
| **iOS** | **identifierForVendor** (IDFV) | Unique to vendor. Resets if all vendor apps are uninstalled. |

## Author

**Godfrey Lebo**
- Email: emorylebo@gmail.com
- GitHub: [emorilebo](https://github.com/emorilebo)
- Website: [godfreylebo.dev](https://godfreylebo.dev)

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
