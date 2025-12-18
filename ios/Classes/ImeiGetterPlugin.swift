import Flutter
import UIKit

public class ImeiGetterPlugin: NSObject, FlutterPlugin {
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: "imei_getter",
            binaryMessenger: registrar.messenger()
        )
        let instance = ImeiGetterPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "getDeviceIdentifier":
            getDeviceIdentifier(result: result)
        case "hasPermission":
            // iOS doesn't require permission for identifierForVendor
            result(true)
        case "requestPermission":
            // iOS doesn't require permission for identifierForVendor
            result(nil)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func getDeviceIdentifier(result: @escaping FlutterResult) {
        // iOS does not provide IMEI access to apps
        // Use identifierForVendor as a stable identifier
        if let identifier = UIDevice.current.identifierForVendor?.uuidString {
             let response: [String: String] = [
                "id": identifier,
                "type": "IDFV"
            ]
            result(response)
        } else {
            result(FlutterError(
                code: "ERROR",
                message: "Failed to get device identifier",
                details: "identifierForVendor is nil"
            ))
        }
    }
}


