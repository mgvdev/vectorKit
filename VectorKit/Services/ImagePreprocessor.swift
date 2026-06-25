import AppKit
import CoreImage
import CoreImage.CIFilterBuiltins

enum ImagePreprocessorError: LocalizedError {
    case cannotRasterize

    var errorDescription: String? {
        switch self {
        case .cannotRasterize: return "Could not read the image data."
        }
    }
}

/// Converts an `NSImage` into the PNG bytes handed to the engine.
///
/// For `.color` mode this is a straight PNG encode. For `.blackAndWhite` mode it first
/// binarizes the image at `settings.bwThreshold` — this is an intentional approximation:
/// VTracer's `bw` colormode has **no threshold parameter**, so we pre-threshold here to give
/// the user control over the black/white cut point.
enum ImagePreprocessor {

    static func pngData(for image: NSImage, settings: VectorizationSettings) throws -> Data {
        guard let cgImage = cgImage(from: image) else { throw ImagePreprocessorError.cannotRasterize }

        let outputCG: CGImage
        if settings.colorMode == .blackAndWhite {
            outputCG = try binarize(cgImage, threshold: settings.bwThreshold)
        } else {
            outputCG = cgImage
        }

        let rep = NSBitmapImageRep(cgImage: outputCG)
        guard let data = rep.representation(using: .png, properties: [:]) else {
            throw ImagePreprocessorError.cannotRasterize
        }
        return data
    }

    private static func cgImage(from image: NSImage) -> CGImage? {
        var rect = CGRect(origin: .zero, size: image.size)
        return image.cgImage(forProposedRect: &rect, context: nil, hints: nil)
    }

    /// Grayscale + threshold to pure black/white using Core Image.
    private static func binarize(_ cgImage: CGImage, threshold: Int) throws -> CGImage {
        let ciImage = CIImage(cgImage: cgImage)

        let mono = CIFilter.colorControls()
        mono.inputImage = ciImage
        mono.saturation = 0
        guard let grayscale = mono.outputImage else { throw ImagePreprocessorError.cannotRasterize }

        let thresholdFilter = CIFilter.colorThreshold()
        thresholdFilter.inputImage = grayscale
        thresholdFilter.threshold = Float(threshold) / 255.0
        guard let output = thresholdFilter.outputImage else { throw ImagePreprocessorError.cannotRasterize }

        let context = CIContext()
        guard let result = context.createCGImage(output, from: ciImage.extent) else {
            throw ImagePreprocessorError.cannotRasterize
        }
        return result
    }
}
