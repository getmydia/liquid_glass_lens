// Draws Apple's glass controls over the kit scene's backdrop on an iPhone and
// writes a snapshot of its own window to Documents/kit.png, which capture.sh
// copies off the device. Not part of the package.
//
// The backdrop is the left column of tool/lab's kit scene with no controls
// (Resources/kit.png, the lab's kit_backdrop render at 2x, written by
// tool/screenshots.sh), drawn at 640x660 points from the top-left corner, so
// the band of colour and text sits where it does under the kit's controls.
// The phone is 430 points wide, so its right part is cut off. The controls,
// in points:
//
//   (24, 48)    glass buttons: Enabled with a play icon, Disabled, and a
//               glassProminent button
//   (24, 112)   a circular glass icon button, two chips (one selected) and
//               a badge
//   (24, 176)   a 260-point slider
//   (24, 280)   a 340-point alert
//   (24, 470)   a 200-point menu
//
// The first three rows match the kit's positions. The kit puts its menu and
// dialog side by side at y 400, which a phone has no room for, so here they
// are stacked over the same diagonal stripes.
//
// The buttons and slider are SwiftUI's own controls at their defaults (the
// glass and glassProminent button styles, the system Slider). SwiftUI has no
// chip or badge, and shows menus and alerts only in system presentations, so
// those four are text in a `glassEffect(in:)` shape: the closest an app draws
// them inline.

import SwiftUI
import UIKit

extension View {
  /// Places the view with its top-left corner at [x], [y], as the kit's
  /// `Positioned` does.
  func at(_ x: CGFloat, _ y: CGFloat) -> some View {
    padding(.leading, x).padding(.top, y)
  }
}

struct KitScene: View {
  let backdrop: UIImage

  var body: some View {
    // The scene is wider than the phone. A GeometryReader takes the screen's
    // size and puts the scene at its top-left corner; any other container
    // grows to the scene's 640 points and the screen centres it, which slides
    // the controls off the left edge.
    GeometryReader { _ in scene }
      .background(.black)
      .clipped()
      .ignoresSafeArea()
      .environment(\.colorScheme, .dark)
      .statusBarHidden()
      .persistentSystemOverlays(.hidden)
  }

  var scene: some View {
    ZStack(alignment: .topLeading) {
      Image(uiImage: backdrop)
        .resizable()
        .frame(width: 640, height: 660)
      HStack(spacing: 12) {
        Button {} label: { Label("Enabled", systemImage: "play.fill") }
          .buttonStyle(.glass)
        Button("Disabled") {}
          .buttonStyle(.glass)
          .disabled(true)
        Button("Prominent") {}
          .buttonStyle(.glassProminent)
      }
      .at(24, 48)
      HStack(spacing: 12) {
        Button {} label: { Image(systemName: "heart") }
          .buttonStyle(.glass)
          .buttonBorderShape(.circle)
        HStack(spacing: 8) {
          Text("Selected")
            .foregroundStyle(.black)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .glassEffect(.regular.tint(.white), in: .capsule)
          Text("Plain")
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .glassEffect(in: .capsule)
        }
        Text("Next Up")
          .font(.system(size: 12))
          .padding(.horizontal, 12)
          .padding(.vertical, 6)
          .glassEffect(in: .capsule)
      }
      .at(24, 112)
      Slider(value: .constant(0.4))
        .frame(width: 260, height: 40)
        .at(24, 176)
      VStack(alignment: .leading, spacing: 12) {
        Text("Remove item").font(.headline)
        Text("This removes the item from the list.")
          .foregroundStyle(.secondary)
        HStack {
          Spacer()
          Button("Cancel") {}
            .buttonStyle(.glass)
          Button("Remove") {}
            .buttonStyle(.glassProminent)
        }
      }
      .padding(20)
      .frame(width: 340)
      .glassEffect(in: .rect(cornerRadius: 28))
      .at(24, 280)
      VStack(alignment: .leading, spacing: 0) {
        ForEach(["Original", "Director cut", "Extended"], id: \.self) { item in
          Text(item)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
      }
      .frame(width: 200)
      .glassEffect(in: .rect(cornerRadius: 20))
      .at(24, 470)
    }
  }
}

/// The backdrop from the app bundle, as the 2x image it is.
func loadBackdrop() -> UIImage {
  guard let url = Bundle.main.url(forResource: "kit", withExtension: "png"),
    let data = try? Data(contentsOf: url),
    let image = UIImage(data: data, scale: 2)
  else { fatalError("CompareNative: kit.png is missing from the bundle") }
  return image
}

/// Where the snapshot goes; capture.sh copies it off the device.
let snapshotURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
  .appendingPathComponent("kit.png")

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
      KitScene(backdrop: loadBackdrop())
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
