import Foundation

/// Lightweight string transforms applied to engine SVG output.
enum SVGPostProcessor {

    /// VTracer emits a transparent background. When the user wants a white background we inject
    /// a full-bleed white `<rect>` as the first child of the root `<svg>` element.
    ///
    /// The rect uses **absolute** coordinates derived from the SVG's `viewBox` (preferred) or its
    /// `width`/`height` attributes. Percentage units (`100%`) are deliberately avoided: macOS's
    /// native `NSImage` SVG renderer ignores the `%` and treats `100%` as `100` user units,
    /// producing a small square instead of a full-bleed background.
    static func applyBackground(_ background: VectorizationSettings.Background, to svg: String) -> String {
        guard background == .white else { return svg }

        // Locate the opening <svg ...> tag and the '>' that closes it.
        guard let openRange = svg.range(of: "<svg"),
              let tagEnd = svg.range(of: ">", range: openRange.upperBound..<svg.endIndex)
        else { return svg }

        let tag = String(svg[openRange.lowerBound..<tagEnd.upperBound])

        let rect = backgroundRect(forSVGTag: tag)
        var result = svg
        result.insert(contentsOf: rect, at: tagEnd.upperBound)
        return result
    }

    /// Builds a white rect sized to the SVG's coordinate system.
    private static func backgroundRect(forSVGTag tag: String) -> String {
        // Prefer viewBox: "min-x min-y width height".
        if let viewBox = attribute("viewBox", in: tag) {
            let parts = viewBox
                .split(whereSeparator: { $0 == " " || $0 == "," })
                .compactMap { Double($0) }
            if parts.count == 4 {
                return rect(x: parts[0], y: parts[1], width: parts[2], height: parts[3])
            }
        }

        // Fall back to width/height attributes (strip any unit suffix like "px").
        if let width = numericValue(of: "width", in: tag),
           let height = numericValue(of: "height", in: tag) {
            return rect(x: 0, y: 0, width: width, height: height)
        }

        // Last resort: percentages. Renders correctly in browsers even if NSImage clips it.
        return ##"<rect x="0" y="0" width="100%" height="100%" fill="#ffffff"/>"##
    }

    private static func rect(x: Double, y: Double, width: Double, height: Double) -> String {
        "<rect x=\"\(format(x))\" y=\"\(format(y))\" width=\"\(format(width))\" height=\"\(format(height))\" fill=\"#ffffff\"/>"
    }

    /// Integer-looking values print without a trailing ".0".
    private static func format(_ value: Double) -> String {
        value == value.rounded() ? String(Int(value)) : String(value)
    }

    /// Extracts the raw value of `name="..."` from a tag.
    private static func attribute(_ name: String, in tag: String) -> String? {
        guard let range = tag.range(of: "\(name)\\s*=\\s*\"[^\"]*\"", options: .regularExpression) else { return nil }
        let match = tag[range]
        guard let first = match.firstIndex(of: "\""),
              let last = match.lastIndex(of: "\""),
              first < last
        else { return nil }
        return String(match[match.index(after: first)..<last])
    }

    /// Leading numeric portion of an attribute (e.g. "200px" -> 200).
    private static func numericValue(of name: String, in tag: String) -> Double? {
        guard let raw = attribute(name, in: tag),
              let numRange = raw.range(of: "[0-9]+(\\.[0-9]+)?", options: .regularExpression)
        else { return nil }
        return Double(raw[numRange])
    }
}
