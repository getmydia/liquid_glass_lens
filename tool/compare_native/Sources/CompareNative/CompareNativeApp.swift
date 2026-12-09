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

/// The same row of glass controls over seven backdrops, one 120-point band
/// each, so the material can be read across what an app puts behind it: the
/// kit scene shows bright stripes and text only. Top to bottom:
///
///   #0C0B0A          an app's own dark background (Mydia's detail page)
///   #1C1B1A          a lifted dark surface
///   #5A5A5A          mid grey
///   #F2F2F2          near white
///   hue gradient     saturated colour, red through blue
///   dark to light    a vertical ramp, as over a poster's fade
///   kit backdrop     the kit scene's stripes and text
///
/// Each band's row, from (24, 34) in the band: a large glass button with a
/// play icon, two 56-point circular glass icon buttons and a glass chip.
/// SwiftUI's own controls at their defaults; the chip is text in a
/// `glassEffect(in:)` capsule, as in [KitScene].
struct BackdropsScene: View {
  let backdrop: UIImage
  static let band: CGFloat = 120

  var body: some View {
    GeometryReader { _ in scene }
      .background(.black)
      .clipped()
      .ignoresSafeArea()
      .environment(\.colorScheme, .dark)
      .statusBarHidden()
      .persistentSystemOverlays(.hidden)
  }

  static func grey(_ v: Double) -> Color {
    Color(red: v / 255, green: v / 255, blue: v / 255)
  }

  var row: some View {
    HStack(spacing: 12) {
      Button {} label: { Label("Resume", systemImage: "play.fill") }
        .buttonStyle(.glass)
        .controlSize(.large)
      ForEach(["heart", "info.circle"], id: \.self) { name in
        Button {} label: {
          Image(systemName: name).font(.system(size: 22)).frame(width: 40, height: 40)
        }
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
      }
      Text("1080p")
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .glassEffect(in: .capsule)
    }
  }

  func band(_ i: Int, @ViewBuilder _ ground: () -> some View) -> some View {
    ground()
      .frame(width: 430, height: Self.band)
      .clipped()
      .overlay(alignment: .topLeading) { row.at(24, 34) }
      .at(0, CGFloat(i) * Self.band)
  }

  var scene: some View {
    ZStack(alignment: .topLeading) {
      band(0) { Color(red: 12 / 255, green: 11 / 255, blue: 10 / 255) }
      band(1) { Color(red: 28 / 255, green: 27 / 255, blue: 26 / 255) }
      band(2) { Self.grey(90) }
      band(3) { Self.grey(242) }
      band(4) {
        LinearGradient(
          colors: [.red, .orange, .yellow, .green, .blue], startPoint: .leading,
          endPoint: .trailing)
      }
      band(5) {
        LinearGradient(
          colors: [Self.grey(12), Self.grey(200)], startPoint: .bottom, endPoint: .top)
      }
      band(6) {
        Image(uiImage: backdrop)
          .resizable()
          .frame(width: 640, height: 660)
          .offset(y: -40)
      }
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

/// `-backdrops` on the launch arguments draws [BackdropsScene] instead of
/// the kit.
let backdropsScene = ProcessInfo.processInfo.arguments.contains("-backdrops")

/// Where the snapshot goes; capture.sh copies it off the device.
let snapshotURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
  .appendingPathComponent(backdropsScene ? "backdrops.png" : "kit.png")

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
        if backdropsScene {
          BackdropsScene(backdrop: loadBackdrop())
        } else {
          KitScene(backdrop: loadBackdrop())
        }
      }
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
