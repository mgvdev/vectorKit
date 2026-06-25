import Foundation

/// The SVG produced by a vectorization run, plus the settings that produced it.
struct VectorizedResult: Equatable {
    let svg: String
    let settings: VectorizationSettings
}
