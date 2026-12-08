// swift-tools-version:6.2
//
// The native reference for the README comparison: Apple's own glass
// (SwiftUI `glassEffect`) over the same backdrops as tool/compare, captured
// on a Mac by capture.sh. Not part of the package.
import PackageDescription

let package = Package(
  name: "CompareNative",
  platforms: [.macOS(.v26)],
  targets: [
    .executableTarget(
      name: "CompareNative",
      swiftSettings: [.swiftLanguageMode(.v5)]
    )
  ]
)
