// Draws one comparison scene with Apple's glass and captures its own window.
// Driven by tool/compare_native/capture.sh; not part of the package.
//
//   CompareNative <panel|showcase> <regular|clear> <backdrop.png> <out.png>
//
// The scenes match tool/compare/lib/main.dart:
//
//   panel      a 400x280 window onto the artwork backdrop, a 320x200 glass
//              rectangle (radius 28) in its centre
//   showcase   a 480x320 window onto the diagonal stripes, a 360x220 glass
//              rectangle (radius 40) in its centre
//
// Both backdrops are tool/compare's own renders (Resources/, written by
// tool/screenshots.sh), shown one image pixel to one device pixel. The label
// is "Glass label" at 22 points, semibold, white, in the system font.
//
// The glass is `glassEffect(_:in:)` at its defaults, with only the variant
// and the shape set. The window server composites it, so neither
// ImageRenderer nor an offscreen draw would show it: the app puts a
// borderless, shadowless window on screen and captures that window with
// ScreenCaptureKit at the display's scale, which needs Screen Recording
// permission for this app. Without it the app asks for it (macOS then lists
// the app in System Settings > Privacy & Security > Screen Recording) and
// exits with status 3.
//
// Exit status: 0 written, 2 bad arguments or capture failed, 3 no Screen
// Recording permission.

import AppKit
import ScreenCaptureKit
import SwiftUI
import UniformTypeIdentifiers

struct SceneSpec {
  let window: CGSize
  let panel: CGSize
  let radius: CGFloat
}

let scenes: [String: SceneSpec] = [
  "panel": SceneSpec(
    window: CGSize(width: 400, height: 280),
    panel: CGSize(width: 320, height: 200), radius: 28),
  "showcase": SceneSpec(
    window: CGSize(width: 480, height: 320),
    panel: CGSize(width: 360, height: 220), radius: 40),
]

let glasses: [String: Glass] = ["regular": .regular, "clear": .clear]

func fail(_ message: String, status: Int32 = 2) -> Never {
  FileHandle.standardError.write(Data("CompareNative: \(message)\n".utf8))
  exit(status)
}

let args = CommandLine.arguments
guard args.count == 5, let spec = scenes[args[1]], let glass = glasses[args[2]] else {
  fail("usage: CompareNative <panel|showcase> <regular|clear> <backdrop.png> <out.png>")
}
let backdropPath = args[3]
let outURL = URL(fileURLWithPath: args[4])
guard let backdrop = NSImage(contentsOfFile: backdropPath) else {
  fail("cannot read \(backdropPath)")
}

struct GlassScene: View {
  let spec: SceneSpec
  let glass: Glass
  let backdrop: NSImage

  var body: some View {
    ZStack {
      Image(nsImage: backdrop)
        .resizable()
        .interpolation(.none)
        .frame(width: spec.window.width, height: spec.window.height)
      Text("Glass label")
        .font(.system(size: 22, weight: .semibold))
        .foregroundStyle(.white)
        .frame(width: spec.panel.width, height: spec.panel.height)
        .glassEffect(glass, in: .rect(cornerRadius: spec.radius))
    }
    .frame(width: spec.window.width, height: spec.window.height)
    .environment(\.colorScheme, .dark)
  }
}

/// Captures the window with ScreenCaptureKit at the display's scale and
/// writes it as an sRGB PNG.
@MainActor func capture(_ window: NSWindow, to url: URL) async throws {
  let content = try await SCShareableContent.excludingDesktopWindows(
    false, onScreenWindowsOnly: true)
  guard
    let target = content.windows.first(where: {
      $0.windowID == CGWindowID(window.windowNumber)
    })
  else { fail("own window \(window.windowNumber) is not on screen") }
  let filter = SCContentFilter(desktopIndependentWindow: target)
  let config = SCStreamConfiguration()
  let scale = CGFloat(filter.pointPixelScale)
  config.width = Int(filter.contentRect.width * scale)
  config.height = Int(filter.contentRect.height * scale)
  config.captureResolution = .best
  config.showsCursor = false
  config.ignoreShadowsSingleWindow = true
  config.shouldBeOpaque = true
  config.colorSpaceName = CGColorSpace.sRGB
  let image = try await SCScreenshotManager.captureImage(
    contentFilter: filter, configuration: config)
  guard
    let dest = CGImageDestinationCreateWithURL(
      url as CFURL, UTType.png.identifier as CFString, 1, nil)
  else { fail("cannot write \(url.path)") }
  CGImageDestinationAddImage(dest, image, nil)
  guard CGImageDestinationFinalize(dest) else { fail("cannot write \(url.path)") }
  print("CompareNative wrote \(url.path) \(image.width)x\(image.height) scale \(scale)")
}

final class Delegate: NSObject, NSApplicationDelegate {
  let spec: SceneSpec
  let glass: Glass
  let backdrop: NSImage
  let outURL: URL
  var window: NSWindow!

  init(spec: SceneSpec, glass: Glass, backdrop: NSImage, outURL: URL) {
    self.spec = spec
    self.glass = glass
    self.backdrop = backdrop
    self.outURL = outURL
  }

  func applicationDidFinishLaunching(_ notification: Notification) {
    if !CGPreflightScreenCaptureAccess() {
      // Lists the app under Screen Recording and shows the system prompt.
      CGRequestScreenCaptureAccess()
      fail(
        "no Screen Recording permission: allow CompareNative in System Settings > "
          + "Privacy & Security > Screen Recording, then run capture.sh again",
        status: 3)
    }
    let screen = NSScreen.main!.visibleFrame
    window = NSWindow(
      contentRect: NSRect(
        x: screen.minX + 80, y: screen.maxY - 80 - spec.window.height,
        width: spec.window.width, height: spec.window.height),
      styleMask: [.borderless], backing: .buffered, defer: false)
    window.hasShadow = false
    window.isOpaque = true
    window.backgroundColor = .black
    window.colorSpace = .sRGB
    window.appearance = NSAppearance(named: .darkAqua)
    window.level = .floating
    window.contentView = NSHostingView(
      rootView: GlassScene(spec: spec, glass: glass, backdrop: backdrop))
    window.orderFrontRegardless()
    Task { @MainActor in
      // Long enough for the window server to composite the glass.
      try? await Task.sleep(for: .seconds(2))
      do {
        try await capture(self.window, to: self.outURL)
      } catch {
        fail("capture failed: \(error)")
      }
      exit(0)
    }
  }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = Delegate(spec: spec, glass: glass, backdrop: backdrop, outURL: outURL)
app.delegate = delegate
app.run()
