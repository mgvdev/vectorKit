import Foundation

/// All tunable vectorization parameters.
///
/// Each property maps to a real VTracer CLI flag (see `VectorizationService.buildArguments`),
/// except `bwThreshold` which has no native engine flag and is applied Swift-side in
/// `ImagePreprocessor`, and `background` which is applied as an SVG post-process.
struct VectorizationSettings: Equatable {

    enum ColorMode: String, CaseIterable, Identifiable {
        case color
        case blackAndWhite

        var id: String { rawValue }
        var label: String { self == .color ? "Color" : "Black & White" }
        /// VTracer `--colormode` value.
        var cliValue: String { self == .color ? "color" : "bw" }
    }

    /// VTracer `--mode` (curve fitting). Higher fidelity → spline.
    enum CurveMode: String, CaseIterable, Identifiable {
        case pixel
        case polygon
        case spline

        var id: String { rawValue }
        var label: String { rawValue.capitalized }
    }

    enum Background: String, CaseIterable, Identifiable {
        case transparent
        case white

        var id: String { rawValue }
        var label: String { rawValue.capitalized }
    }

    var colorMode: ColorMode = .color
    var curveMode: CurveMode = .spline
    /// `--hierarchical cutout` when true, otherwise `stacked`. Color mode only.
    var cutout: Bool = false

    /// `-p color_precision`, significant bits per channel. Higher → more colors. 1...8.
    var colorPrecision: Int = 6
    /// `-g gradient_step`, color difference between gradient layers. 1...32.
    var gradientStep: Int = 16
    /// `-f filter_speckle`, discard patches smaller than X px. 0...16.
    var filterSpeckle: Int = 4
    /// `-c corner_threshold` degrees. Higher → smoother corners. 0...180.
    var cornerThreshold: Int = 60
    /// `-l segment_length`. 3.5...10.
    var segmentLength: Double = 4.0
    /// `-s splice_threshold` degrees. 0...180.
    var spliceThreshold: Int = 45
    /// `--path_precision`, decimal places in path strings. Higher → more precise paths. 1...8.
    var pathPrecision: Int = 8

    /// Swift-side binarization threshold for B&W mode (VTracer `bw` has no threshold flag). 0...255.
    var bwThreshold: Int = 128

    var background: Background = .transparent

    static let `default` = VectorizationSettings()
}
