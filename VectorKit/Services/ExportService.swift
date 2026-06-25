import AppKit
import UniformTypeIdentifiers

/// Writes results to disk via a native Save panel.
enum ExportService {

    /// Presents a Save panel for an SVG file and writes `svg` if confirmed.
    /// Returns the written URL, or nil if cancelled. Throws on write failure.
    @discardableResult
    static func saveSVG(_ svg: String, suggestedName: String) throws -> URL? {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.svg]
        panel.nameFieldStringValue = "\(suggestedName).svg"
        panel.canCreateDirectories = true
        panel.title = "Export SVG"

        guard panel.runModal() == .OK, let url = panel.url else { return nil }
        try svg.write(to: url, atomically: true, encoding: .utf8)
        return url
    }
}
