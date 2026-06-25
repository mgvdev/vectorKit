import Foundation

/// Named bundles of `VectorizationSettings` tuned for common source-image types.
enum VectorizationPreset: String, CaseIterable, Identifiable {
    case logo = "Logo"
    case icon = "Icon"
    case illustration = "Illustration"
    case photoStylized = "Photo (stylized)"
    case blackAndWhite = "Black & White"

    var id: String { rawValue }
    var label: String { rawValue }

    /// The concrete settings this preset applies.
    var settings: VectorizationSettings {
        var s = VectorizationSettings.default
        switch self {
        case .logo:
            s.colorMode = .color
            s.curveMode = .spline
            s.colorPrecision = 8
            s.gradientStep = 16
            s.filterSpeckle = 4
            s.cornerThreshold = 60
            s.spliceThreshold = 45
        case .icon:
            s.colorMode = .color
            s.curveMode = .polygon
            s.colorPrecision = 6
            s.filterSpeckle = 8
            s.cornerThreshold = 80
            s.spliceThreshold = 45
        case .illustration:
            s.colorMode = .color
            s.curveMode = .spline
            s.colorPrecision = 7
            s.filterSpeckle = 2
            s.cornerThreshold = 50
            s.gradientStep = 16
        case .photoStylized:
            s.colorMode = .color
            s.curveMode = .spline
            s.colorPrecision = 5
            s.filterSpeckle = 1
            s.gradientStep = 24
            s.cornerThreshold = 40
        case .blackAndWhite:
            s.colorMode = .blackAndWhite
            s.curveMode = .spline
            s.filterSpeckle = 4
            s.cornerThreshold = 60
            s.bwThreshold = 128
        }
        return s
    }
}
