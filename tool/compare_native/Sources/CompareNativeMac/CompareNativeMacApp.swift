// The macOS app: draws a scene from Sources/Shared in a 430x800-point window
// with no title bar, so SwiftUI's own macOS glass can be compared with the
// kit, and writes its window number to the file named by `-windowIdFile`, for
// capture-mac.sh to `screencapture` that window. Not part of the package.
//
// A real window is captured rather than an in-process render: AppKit's
// offscreen rendering (cacheDisplay, ImageRenderer) draws no glass.

import AppKit
import SwiftUI

/// The backdrop from the app bundle, as the 2x image it is.
func loadBackdrop() -> NSImage {
  guard let url = Bundle.main.url(forResource: "kit", withExtension: "png"),
    let image = NSImage(contentsOf: url)
  else { fatalError("CompareNativeMac: kit.png is missing from the bundle") }
  // The PNG is 2x: its point size is half its pixel size.
  if let rep = image.representations.first {
    image.size = NSSize(width: rep.pixelsWide / 2, height: rep.pixelsHigh / 2)
  }
  return image
}

let arguments = ProcessInfo.processInfo.arguments

/// `-backdrops` draws [BackdropsScene], `-calibration` [CalibrationScene]
/// and `-lens` [LensScene] instead of the kit.
let backdropsScene = arguments.contains("-backdrops")
let calibrationScene = arguments.contains("-calibration")
let lensScene = arguments.contains("-lens")

/// Where the window number goes, from `-windowIdFile <path>`.
let windowIdFile: String? = arguments.firstIndex(of: "-windowIdFile")
  .flatMap { $0 + 1 < arguments.count ? arguments[$0 + 1] : nil }

@MainActor func reportWindow() {
  NSApp.activate()
  guard let window = NSApp.windows.first(where: { $0.isVisible }) else {
    print("CompareNativeMac: no visible window")
    return
  }
  window.makeKeyAndOrderFront(nil)
  let number = String(window.windowNumber)
  print("CompareNativeMac window \(number)")
  if let path = windowIdFile {
    try? number.write(toFile: path, atomically: true, encoding: .utf8)
  }
}

@main
struct CompareNativeMacApp: App {
  var body: some Scene {
    WindowGroup {
      Group {
        if lensScene {
          LensScene()
        } else if calibrationScene {
          CalibrationScene()
        } else if backdropsScene {
          BackdropsScene(backdrop: Image(nsImage: loadBackdrop()))
        } else {
          KitScene(backdrop: Image(nsImage: loadBackdrop()))
        }
      }
      // The lens grid runs to y 920.
      .frame(width: 430, height: lensScene ? 960 : 800)
      .task {
        // Long enough for the glass to settle after launch.
        try? await Task.sleep(for: .seconds(2))
        reportWindow()
      }
    }
    .windowStyle(.hiddenTitleBar)
    .windowResizability(.contentSize)
  }
}
