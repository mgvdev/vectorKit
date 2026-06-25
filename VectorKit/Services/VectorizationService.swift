import AppKit

enum VectorizationError: LocalizedError {
    case engineMissing
    case engineFailed(String)

    var errorDescription: String? {
        switch self {
        case .engineMissing:
            return "The vectorization engine could not be found in the app bundle."
        case .engineFailed(let message):
            return "Vectorization failed: \(message)"
        }
    }
}

/// Drives the bundled VTracer CLI: encodes the image, builds CLI arguments, runs the process,
/// and returns post-processed SVG. Cancellation propagates to the child process.
struct VectorizationService {
    /// URL of the bundled `vtracer` executable. Nil if it could not be located.
    let executableURL: URL?
    let tempManager: TemporaryFileManager

    init(executableURL: URL?, tempManager: TemporaryFileManager = TemporaryFileManager()) {
        self.executableURL = executableURL
        self.tempManager = tempManager
    }

    /// Resolves the engine bundled in `Resources/vtracer`.
    static func makeDefault() -> VectorizationService {
        let url = Bundle.main.url(forResource: "vtracer", withExtension: nil)
        return VectorizationService(executableURL: url)
    }

    func vectorize(image: NSImage, settings: VectorizationSettings) async throws -> String {
        guard let executableURL else { throw VectorizationError.engineMissing }

        let pngData = try ImagePreprocessor.pngData(for: image, settings: settings)

        let inputURL = tempManager.makeTempURL(ext: "png")
        let outputURL = tempManager.makeTempURL(ext: "svg")
        try pngData.write(to: inputURL)
        defer { tempManager.remove(inputURL) }

        let arguments = Self.buildArguments(input: inputURL, output: outputURL, settings: settings)
        let result = try await ProcessRunner.run(executable: executableURL, arguments: arguments)

        try Task.checkCancellation()

        guard result.status == 0 else {
            let message = String(data: result.stderr, encoding: .utf8)?
                .trimmingCharacters(in: .whitespacesAndNewlines)
            throw VectorizationError.engineFailed(message?.isEmpty == false ? message! : "exit code \(result.status)")
        }

        let rawSVG = try String(contentsOf: outputURL, encoding: .utf8)
        tempManager.remove(outputURL)

        return SVGPostProcessor.applyBackground(settings.background, to: rawSVG)
    }

    /// Maps settings to VTracer CLI flags. See `VectorizationSettings` for the per-flag meaning.
    static func buildArguments(input: URL, output: URL, settings: VectorizationSettings) -> [String] {
        var args: [String] = [
            "--input", input.path,
            "--output", output.path,
            "--colormode", settings.colorMode.cliValue,
            "--mode", settings.curveMode.rawValue,
            "-f", String(settings.filterSpeckle),
            "-c", String(settings.cornerThreshold),
            "-l", String(format: "%.1f", settings.segmentLength),
            "-s", String(settings.spliceThreshold),
            "--path_precision", String(settings.pathPrecision),
        ]

        // Color-only parameters.
        if settings.colorMode == .color {
            args += [
                "--hierarchical", settings.cutout ? "cutout" : "stacked",
                "-p", String(settings.colorPrecision),
                "-g", String(settings.gradientStep),
            ]
        }

        return args
    }
}
