import AppKit
import UniformTypeIdentifiers

enum ImageImportError: LocalizedError {
    case unreadable(URL)

    var errorDescription: String? {
        switch self {
        case .unreadable(let url):
            return "Could not read an image from \(url.lastPathComponent)."
        }
    }
}

/// Handles importing raster images from an Open panel or drag & drop.
enum ImageImportService {

    /// Raster formats accepted by the app.
    static let supportedTypes: [UTType] = [.png, .jpeg, .heic, .tiff]

    /// Presents an Open panel and returns the chosen file URL, or nil if cancelled.
    static func runOpenPanel() -> URL? {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = supportedTypes
        panel.prompt = "Open"
        panel.message = "Choose an image to vectorize"
        return panel.runModal() == .OK ? panel.url : nil
    }

    static func load(from url: URL) throws -> ImportedImage {
        guard let image = NSImage(contentsOf: url) else { throw ImageImportError.unreadable(url) }
        return ImportedImage(image: image, sourceURL: url, pixelSize: pixelSize(of: image))
    }

    static func load(from data: Data, sourceURL: URL? = nil) throws -> ImportedImage {
        guard let image = NSImage(data: data) else {
            throw ImageImportError.unreadable(sourceURL ?? URL(fileURLWithPath: "image"))
        }
        return ImportedImage(image: image, sourceURL: sourceURL, pixelSize: pixelSize(of: image))
    }

    /// Pixel dimensions from the underlying bitmap rep (falls back to point size).
    private static func pixelSize(of image: NSImage) -> CGSize {
        if let rep = image.representations.first {
            return CGSize(width: rep.pixelsWide, height: rep.pixelsHigh)
        }
        return image.size
    }
}
