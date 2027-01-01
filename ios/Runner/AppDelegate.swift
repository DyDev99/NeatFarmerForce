import Flutter
import GoogleMaps
import UIKit
import workmanager_apple

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if let key = Bundle.main.object(forInfoDictionaryKey: "GoogleMapsApiKey") as? String, !key.isEmpty {
      GMSServices.provideAPIKey(key)
    }
    // The background sync runs in an engine of its own, which needs the plugins
    // too. See lib/features/sync/data/background_sync.dart.
    WorkmanagerPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    // iOS ends the app when a task is planned that was not registered here, and
    // registerLaunchHandlers() only knows tasks of an earlier start.
    WorkmanagerPlugin.registerPeriodicTask(
      withIdentifier: "com.neatfarmerforce.nff.sync", earliestBeginInSeconds: NSNumber(value: 15 * 60))
    WorkmanagerPlugin.registerLaunchHandlers()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    // Read by lib/core/utilities/app_keys.dart.
    FlutterMethodChannel(
      name: "nff/keys", binaryMessenger: engineBridge.applicationRegistrar.messenger()
    ).setMethodCallHandler { call, result in
      switch call.method {
      case "serverHost":
        result(Bundle.main.object(forInfoDictionaryKey: "ServerHost") as? String ?? "")
      case "serverKey":
        result(Bundle.main.object(forInfoDictionaryKey: "ServerKey") as? String ?? "")
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
