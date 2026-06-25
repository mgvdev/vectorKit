import SwiftUI
import AppKit

/// Renders an SVG string natively via `NSImage` (macOS parses SVG into a vector-backed
/// `_NSSVGImageRep`). An `NSImageView` scales it crisply to fit.
///
/// This deliberately avoids `WKWebView`: under App Sandbox the WebContent helper process needs
/// a raft of additional entitlements/XPC lookups (launchservicesd, coreservicesd, RunningBoard)
/// and crashes without them. Native rendering sidesteps that entirely.
struct SVGImageView: NSViewRepresentable {
    let svg: String

    func makeNSView(context: Context) -> NSImageView {
        let view = NSImageView()
        view.imageScaling = .scaleProportionallyUpOrDown
        view.imageAlignment = .alignCenter
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        view.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        view.setContentHuggingPriority(.defaultLow, for: .horizontal)
        view.setContentHuggingPriority(.defaultLow, for: .vertical)
        return view
    }

    func updateNSView(_ view: NSImageView, context: Context) {
        view.image = NSImage(data: Data(svg.utf8))
    }
}
