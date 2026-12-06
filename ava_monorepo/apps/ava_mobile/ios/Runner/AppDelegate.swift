import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  private let hardwareBridge = IOSHardwareBridge()
  private let keychainBridge = IOSSecurityKeychain()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    if let controller = window?.rootViewController as? FlutterViewController {
      let hwChannel = FlutterMethodChannel(
        name: "com.hooshaban.ava/hardware",
        binaryMessenger: controller.binaryMessenger
      )
      hwChannel.setMethodCallHandler { [weak self] call, result in
        guard let self = self else { return }
        if call.method == "getHardwareSnapshot" {
          result(self.hardwareBridge.getHardwareSnapshot())
        } else {
          result(FlutterMethodNotImplemented)
        }
      }

      let secChannel = FlutterMethodChannel(
        name: "com.hooshaban.ava/security",
        binaryMessenger: controller.binaryMessenger
      )
      secChannel.setMethodCallHandler { [weak self] call, result in
        guard let self = self else { return }
        if call.method == "ensureDeviceMasterKey" {
          result(self.keychainBridge.ensureMasterKeyExists())
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  override func applicationDidReceiveMemoryWarning(_ application: UIApplication) {
    super.applicationDidReceiveMemoryWarning(application)
    // Forward iOS Jetsam memory pressure immediately to native C++ inference core.
    hardwareBridge.notifyMemoryWarningToNativeCore()
  }
}
