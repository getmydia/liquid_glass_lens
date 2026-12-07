import Cocoa
import FlutterMacOS

/// Reports Reduce Transparency and Increase Contrast to the Flutter glass
/// over `liquid_glass_lens/accessibility`.
public final class LiquidGlassLensPlugin: NSObject, FlutterPlugin {
  static let channelName = "liquid_glass_lens/accessibility"

  private let channel: FlutterMethodChannel
  /// Registered with the workspace center, so removed from that one.
  private var accessibilityObserver: NSObjectProtocol?

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: Self.channelName, binaryMessenger: messenger)
    super.init()
    accessibilityObserver = NSWorkspace.shared.notificationCenter.addObserver(
      forName: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification,
      object: nil, queue: .main
    ) { [weak self] _ in
      self?.channel.invokeMethod(
        "glassAccessibilityChanged", arguments: Self.glassAccessibility())
    }
  }

  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = LiquidGlassLensPlugin(messenger: registrar.messenger)
    registrar.addMethodCallDelegate(instance, channel: instance.channel)
  }

  public func detachFromEngine(for registrar: FlutterPluginRegistrar) {
    removeObserver()
    channel.setMethodCallHandler(nil)
  }

  deinit {
    removeObserver()
  }

  private func removeObserver() {
    if let accessibilityObserver {
      NSWorkspace.shared.notificationCenter.removeObserver(accessibilityObserver)
    }
    accessibilityObserver = nil
  }

  /// Reduce Transparency and Increase Contrast, for the Flutter glass.
  static func glassAccessibility() -> [String: Bool] {
    let workspace = NSWorkspace.shared
    return [
      "reduceTransparency": workspace.accessibilityDisplayShouldReduceTransparency,
      "increaseContrast": workspace.accessibilityDisplayShouldIncreaseContrast,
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
