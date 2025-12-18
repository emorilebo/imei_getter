/// Types of device identifiers that can be retrieved.
enum DeviceIdentifierType {
  /// International Mobile Equipment Identity (Android < 10).
  imei,

  /// Android ID (Android 10+, or fallback).
  androidId,

  /// Identifier for Vendor (iOS).
  idfv,

  /// Unknown identifier type.
  unknown,
}

/// A class that holds the device identifier and its type.
class DeviceIdentifier {
  /// The actual identifier value.
  final String? id;

  /// The type of the identifier.
  final DeviceIdentifierType type;

  DeviceIdentifier(this.id, this.type);

  @override
  String toString() => 'DeviceIdentifier(id: $id, type: $type)';
}
