import AppKit

/// A raster image the user has imported, ready to be vectorized.
struct ImportedImage: Equatable {
    let image: NSImage
    /// Source file URL, if imported from disk (nil for in-memory drops).
    let sourceURL: URL?
    /// Pixel dimensions of the image.
    let pixelSize: CGSize

    /// A sensible base filename (no extension) for exports.
    var suggestedExportName: String {
        sourceURL?.deletingPathExtension().lastPathComponent ?? "Untitled"
    }
}
