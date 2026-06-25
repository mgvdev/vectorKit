import Foundation

/// Owns a private scratch directory for transient input/output files passed to the engine.
/// The directory is removed when the instance is deallocated.
final class TemporaryFileManager {
    let root: URL

    init() {
        root = FileManager.default.temporaryDirectory
            .appendingPathComponent("VectorKit-\(UUID().uuidString)", isDirectory: true)
        try? FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    }

    /// A unique URL inside the scratch directory with the given extension. Does not create a file.
    func makeTempURL(ext: String) -> URL {
        root.appendingPathComponent(UUID().uuidString).appendingPathExtension(ext)
    }

    func remove(_ url: URL) {
        try? FileManager.default.removeItem(at: url)
    }

    deinit {
        try? FileManager.default.removeItem(at: root)
    }
}
