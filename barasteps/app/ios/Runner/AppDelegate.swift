import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // When the app depends on bara_health, register HealthKit background
    // delivery here, before Flutter starts (bara_health README, "App setup — iOS"):
    //   import bara_health
    //   BaraHealthBackground.register()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    // Walk Live Activity + widget/control commands (BaraWalkChannel.swift,
    // added to the Runner target by tool/ios/add_widget_target.rb).
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "BaraWalkChannel") {
      BaraWalkChannel.register(with: registrar)
    }
  }
}
