import Foundation

/// UI-facing state of the vectorization pipeline.
enum VectorizationState: Equatable {
    /// No image imported yet.
    case empty
    /// Vectorization in progress.
    case loading
    /// A vectorized result is available.
    case success
    /// Something failed; carries a user-readable message.
    case error(String)
}
