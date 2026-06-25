import XCTest
@testable import VectorKit

final class VectorizationLogicTests: XCTestCase {

    private let input = URL(fileURLWithPath: "/tmp/in.png")
    private let output = URL(fileURLWithPath: "/tmp/out.svg")

    func testColorModeIncludesColorFlags() {
        var settings = VectorizationSettings.default
        settings.colorMode = .color
        settings.colorPrecision = 7
        settings.gradientStep = 20
        settings.cutout = true

        let args = VectorizationService.buildArguments(input: input, output: output, settings: settings)

        XCTAssertEqual(value(after: "--colormode", in: args), "color")
        XCTAssertEqual(value(after: "-p", in: args), "7")
        XCTAssertEqual(value(after: "-g", in: args), "20")
        XCTAssertEqual(value(after: "--hierarchical", in: args), "cutout")
    }

    func testBlackAndWhiteModeOmitsColorFlags() {
        var settings = VectorizationSettings.default
        settings.colorMode = .blackAndWhite

        let args = VectorizationService.buildArguments(input: input, output: output, settings: settings)

        XCTAssertEqual(value(after: "--colormode", in: args), "bw")
        XCTAssertFalse(args.contains("-p"))
        XCTAssertFalse(args.contains("-g"))
        XCTAssertFalse(args.contains("--hierarchical"))
    }

    func testAlwaysPassesCoreFlags() {
        let settings = VectorizationSettings.default
        let args = VectorizationService.buildArguments(input: input, output: output, settings: settings)

        XCTAssertEqual(value(after: "--input", in: args), input.path)
        XCTAssertEqual(value(after: "--output", in: args), output.path)
        XCTAssertEqual(value(after: "--mode", in: args), "spline")
        XCTAssertEqual(value(after: "-f", in: args), "4")
        XCTAssertEqual(value(after: "--path_precision", in: args), "8")
    }

    func testWhiteBackgroundInjectsAbsoluteRectFromWidthHeight() {
        let svg = #"<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10"><path d="M0 0"/></svg>"#
        let result = SVGPostProcessor.applyBackground(.white, to: svg)
        // Absolute dimensions, not percentages (NSImage ignores %).
        XCTAssertTrue(result.contains(##"width="10""##))
        XCTAssertTrue(result.contains(##"fill="#ffffff""##))
        XCTAssertFalse(result.contains("100%"))
        // Rect must come before the first path.
        let rectIndex = result.range(of: "<rect")!.lowerBound
        let pathIndex = result.range(of: "<path")!.lowerBound
        XCTAssertLessThan(rectIndex, pathIndex)
    }

    func testWhiteBackgroundPrefersViewBox() {
        let svg = #"<svg viewBox="0 0 320 240" width="100%"><path d="M0 0"/></svg>"#
        let result = SVGPostProcessor.applyBackground(.white, to: svg)
        XCTAssertTrue(result.contains(##"width="320""##))
        XCTAssertTrue(result.contains(##"height="240""##))
    }

    func testTransparentBackgroundLeavesSVGUnchanged() {
        let svg = #"<svg><path d="M0 0"/></svg>"#
        XCTAssertEqual(SVGPostProcessor.applyBackground(.transparent, to: svg), svg)
    }

    func testBlackAndWhitePresetSelectsBWMode() {
        XCTAssertEqual(VectorizationPreset.blackAndWhite.settings.colorMode, .blackAndWhite)
        XCTAssertEqual(VectorizationPreset.logo.settings.colorPrecision, 8)
    }

    // MARK: - Helpers

    private func value(after flag: String, in args: [String]) -> String? {
        guard let index = args.firstIndex(of: flag), index + 1 < args.count else { return nil }
        return args[index + 1]
    }
}
