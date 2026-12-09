// The iOS app: draws a scene from Sources/Shared on an iPhone and writes a
// snapshot of its own window to Documents/<scene>.png, which capture.sh
// copies off the device. Not part of the package.

import SwiftUI
import UIKit

/// The backdrop from the app bundle, as the 2x image it is.
func loadBackdrop() -> UIImage {
  guard let url = Bundle.main.url(forResource: "kit", withExtension: "png"),
    let data = try? Data(contentsOf: url),
    let image = UIImage(data: data, scale: 2)
  else { fatalError("CompareNative: kit.png is missing from the bundle") }
  return image
}

/// `-backdrops`, `-calibration`, `-lens` or `-blur` on the launch arguments draws
/// that scene instead of the kit.
let arguments = ProcessInfo.processInfo.arguments
let backdropsScene = arguments.contains("-backdrops")
let calibrationScene = arguments.contains("-calibration")
let lensScene = arguments.contains("-lens")
let blurScene = arguments.contains("-blur")
let sceneName =
  blurScene ? "blur" : lensScene ? "lens" : calibrationScene ? "calibration" : backdropsScene ? "backdrops" : "kit"

/// Where the snapshot goes; capture.sh copies it off the device.
let snapshotURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
  .appendingPathComponent("\(sceneName).png")

/// Snapshots the key window at the screen's scale into Documents/kit.png.
@MainActor func snapshot() {
  guard
    let window = UIApplication.shared.connectedScenes
      .compactMap({ $0 as? UIWindowScene }).first?.keyWindow
  else {
    print("CompareNative: no key window")
    return
  }
  let format = UIGraphicsImageRendererFormat()
  format.scale = window.screen.scale
  format.opaque = true
  let image = UIGraphicsImageRenderer(bounds: window.bounds, format: format).image { _ in
    window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
  }
  let url = snapshotURL
  do {
    try image.pngData()?.write(to: url, options: .atomic)
    print("CompareNative wrote \(url.path) at scale \(format.scale)")
  } catch {
    print("CompareNative: cannot write \(url.path): \(error)")
  }
}

@main
struct CompareNativeApp: App {
  var body: some Scene {
    WindowGroup {
      Group {
        if blurScene {
          BlurScene()
        } else if lensScene {
          LensScene()
        } else if calibrationScene {
          CalibrationScene()
        } else if backdropsScene {
          BackdropsScene(backdrop: Image(uiImage: loadBackdrop()))
        } else {
          KitScene(backdrop: Image(uiImage: loadBackdrop()))
        }
      }
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
        .task {
          // A snapshot left from an earlier launch must not be copied as
          // this one.
          try? FileManager.default.removeItem(at: snapshotURL)
          // Long enough for the glass to settle after launch.
          try? await Task.sleep(for: .seconds(2))
          snapshot()
        }
    }
  }
}
