// The scenes Apple's glass controls are drawn in, shared by the iOS app
// (Sources/CompareNative) and the macOS app (Sources/CompareNativeMac). Each
// app supplies the backdrop image and its own window chrome. Not part of the
// package.
//
// KitScene is the kit scene's backdrop (Resources/kit.png, the lab's
// kit_backdrop render at 2x, written by tool/screenshots.sh), drawn at
// 640x660 points from the top-left corner, so the band of colour and text sits
// where it does under the kit's controls. The window is 430 points wide, so
// its right part is cut off. The controls, in points:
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
// dialog side by side at y 400, which a 430-point window has no room for, so
// here they are stacked over the same diagonal stripes.
//
// The buttons and slider are SwiftUI's own controls at their defaults (the
// glass and glassProminent button styles, the system Slider). SwiftUI has no
// chip or badge, and shows menus and alerts only in system presentations, so
// those four are text in a `glassEffect(in:)` shape: the closest an app draws
// them inline.

import SwiftUI

extension View {
  /// Places the view with its top-left corner at [x], [y], as the kit's
  /// `Positioned` does.
  func at(_ x: CGFloat, _ y: CGFloat) -> some View {
    padding(.leading, x).padding(.top, y)
  }
}

struct KitScene: View {
  let backdrop: Image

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
  }

  var scene: some View {
    ZStack(alignment: .topLeading) {
      backdrop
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

/// The same row of glass controls over seven backdrops, one 112-point band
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
  let backdrop: Image
  static let band: CGFloat = 112

  var body: some View {
    GeometryReader { _ in scene }
      .background(.black)
      .clipped()
      .ignoresSafeArea()
      .environment(\.colorScheme, .dark)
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
        backdrop
          .resizable()
          .frame(width: 640, height: 660)
          .offset(y: -40)
      }
    }
  }
}

/// The calibration grid: one glyph-free circular glass button over each of
/// 54 flat grounds, so the material's transfer from backdrop to glass can be
/// measured per colour rather than read off a scene. Six columns of 70
/// points by nine rows of 74, from y 40 (below the macOS title bar); the
/// button is centred in its cell.
///
///   rows 0-3   24 greys: [CalibrationScene.greys]
///   rows 4-8   30 colours: ten hues 36 degrees apart, each at full
///              saturation and brightness, at brightness 0.55, and at
///              saturation 0.5
///
/// tool/lab's `calibration` scene draws the same grid with the kit.
struct CalibrationScene: View {
  static let greys: [Double] = [
    0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112,
    128, 144, 160, 176, 192, 208, 224, 232, 240, 248, 252, 255,
  ]
  static let cell = CGSize(width: 70, height: 74)
  static let top: CGFloat = 40

  static var grounds: [Color] {
    greys.map { Color(.sRGB, red: $0 / 255, green: $0 / 255, blue: $0 / 255) }
      + [(1.0, 1.0), (1.0, 0.55), (0.5, 1.0)].flatMap { s, v in
        (0..<10).map { Color(hue: Double($0) / 10, saturation: s, brightness: v) }
      }
  }

  var body: some View {
    GeometryReader { _ in scene }
      .background(.black)
      .clipped()
      .ignoresSafeArea()
      .environment(\.colorScheme, .dark)
  }

  var scene: some View {
    ZStack(alignment: .topLeading) {
      ForEach(Array(Self.grounds.enumerated()), id: \.offset) { i, ground in
        ground
          .frame(width: Self.cell.width, height: Self.cell.height)
          .overlay {
            Button {} label: { Color.clear.frame(width: 40, height: 40) }
              .buttonStyle(.glass)
              .buttonBorderShape(.circle)
          }
          .at(CGFloat(i % 6) * Self.cell.width, Self.top + CGFloat(i / 6) * Self.cell.height)
      }
    }
  }
}
