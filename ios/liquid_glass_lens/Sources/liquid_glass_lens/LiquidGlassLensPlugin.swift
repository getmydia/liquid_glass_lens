import Flutter
import UIKit

/// Reports Reduce Transparency and Increase Contrast (Darker System Colors)
/// to the Flutter glass over `liquid_glass_lens/accessibility`.
public final class LiquidGlassLensPlugin: NSObject, FlutterPlugin {
  static let channelName = "liquid_glass_lens/accessibility"

  private let channel: FlutterMethodChannel
  private var observers: [NSObjectProtocol] = []

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: Self.channelName, binaryMessenger: messenger)
    super.init()
    for name in [
      UIAccessibility.reduceTransparencyStatusDidChangeNotification,
      UIAccessibility.darkerSystemColorsStatusDidChangeNotification,
    ] {
      observers.append(
        NotificationCenter.default.addObserver(
          forName: name, object: nil, queue: .main
        ) { [weak self] _ in
          self?.channel.invokeMethod(
            "glassAccessibilityChanged", arguments: Self.glassAccessibility())
        })
    }
  }

  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = LiquidGlassLensPlugin(messenger: registrar.messenger())
    registrar.addMethodCallDelegate(instance, channel: instance.channel)
    registrar.publish(instance)
  }

  public func detachFromEngine(for registrar: FlutterPluginRegistrar) {
    observers.forEach(NotificationCenter.default.removeObserver)
    observers = []
    channel.setMethodCallHandler(nil)
  }

  /// Reduce Transparency and Increase Contrast, for the Flutter glass.
  static func glassAccessibility() -> [String: Bool] {
    [
      "reduceTransparency": UIAccessibility.isReduceTransparencyEnabled,
      "increaseContrast": UIAccessibility.isDarkerSystemColorsEnabled,
    ]
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    if call.method == "glassAccessibility" {
      result(Self.glassAccessibility())
    } else {
      result(FlutterMethodNotImplemented)
    }
  }
}
