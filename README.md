# VectorKit

Native macOS app (SwiftUI, MVVM) that imports a raster image, vectorizes it with
[VTracer](https://github.com/visioncortex/vtracer), and exports SVG.

- **Min target:** macOS 15
- **Engine:** the VTracer CLI is bundled at `VectorKit/Resources/vtracer` and invoked via
  `Process` against temp files. Runs fine under App Sandbox (the helper lives inside the app
  bundle and is ad-hoc signed by a build phase).
- **SVG preview:** rendered natively via `NSImage` (`SVGImageView`). WKWebView was avoided on
  purpose — its sandboxed WebContent helper crashes without a long list of extra XPC entitlements.
- **Export:** SVG (V1).

## Build & run

```sh
xcodebuild -project VectorKit.xcodeproj -scheme VectorKit -destination 'platform=macOS' build
xcodebuild -project VectorKit.xcodeproj -scheme VectorKit -destination 'platform=macOS' test
```

Or open `VectorKit.xcodeproj` in Xcode and run.

## Flow

Drop an image (or **Open Image**) → original shows → vectorization runs automatically →
side-by-side preview. Adjust presets/sliders (debounced; in-flight runs are cancelled and
replaced) → **Export SVG**.

## Settings → VTracer flag mapping

See `VectorizationService.buildArguments` and `VectorizationSettings`. Notable approximations:

- **B&W threshold** — VTracer's `bw` colormode has no threshold flag, so the image is
  pre-binarized in Swift (`ImagePreprocessor`, Core Image grayscale + `CIColorThreshold`).
- **White background** — VTracer output is transparent; a full-bleed white `<rect>` is injected
  post-hoc (`SVGPostProcessor`).

## Rebuilding the bundled engine

The committed `vtracer` binary is **arm64-only**. To rebuild (or produce a universal2 binary
before distribution):

```sh
cargo install vtracer --root build --force
cp build/bin/vtracer VectorKit/Resources/vtracer
chmod +x VectorKit/Resources/vtracer
```
