import SwiftUI

/// Sidebar of presets and manual vectorization controls. Each control binds directly to a
/// `VectorizationSettings` property; editing one clears the active preset selection.
struct SettingsPanelView: View {
    @ObservedObject var viewModel: VectorizationViewModel

    private var settings: Binding<VectorizationSettings> { $viewModel.settings }

    var body: some View {
        Form {
            Section("Preset") {
                Picker("Preset", selection: presetSelection) {
                    Text("Custom").tag(VectorizationPreset?.none)
                    ForEach(VectorizationPreset.allCases) { preset in
                        Text(preset.label).tag(VectorizationPreset?.some(preset))
                    }
                }
                .pickerStyle(.menu)
                .labelsHidden()
            }

            Section("Mode") {
                Picker("Color mode", selection: settings.colorMode) {
                    ForEach(VectorizationSettings.ColorMode.allCases) { mode in
                        Text(mode.label).tag(mode)
                    }
                }
                .pickerStyle(.segmented)

                Picker("Path mode", selection: settings.curveMode) {
                    ForEach(VectorizationSettings.CurveMode.allCases) { mode in
                        Text(mode.label).tag(mode)
                    }
                }
            }

            if viewModel.settings.colorMode == .color {
                Section("Color") {
                    stepperRow("Colors (precision)", value: settings.colorPrecision, range: 1...8)
                    stepperRow("Gradient step", value: settings.gradientStep, range: 1...32)
                    Toggle("Cutout (non-stacked)", isOn: settings.cutout)
                }
            } else {
                Section("Black & White") {
                    sliderRow("Threshold", value: bwThresholdDouble, range: 0...255, format: "%.0f")
                }
            }

            Section("Detail") {
                stepperRow("Speckle removal (px)", value: settings.filterSpeckle, range: 0...16)
                stepperRow("Path precision", value: settings.pathPrecision, range: 1...8)
            }

            Section("Curves") {
                stepperRow("Corner threshold°", value: settings.cornerThreshold, range: 0...180)
                stepperRow("Splice threshold°", value: settings.spliceThreshold, range: 0...180)
                sliderRow("Segment length", value: settings.segmentLength, range: 3.5...10, format: "%.1f")
            }

            Section("Output") {
                Picker("Background", selection: settings.background) {
                    ForEach(VectorizationSettings.Background.allCases) { bg in
                        Text(bg.label).tag(bg)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section {
                Button("Reset settings", role: .destructive) {
                    viewModel.resetSettings()
                }
                .frame(maxWidth: .infinity)
            }
        }
        .formStyle(.grouped)
        .disabled(!viewModel.hasImage)
    }

    // MARK: - Bindings & rows

    /// Picker binding: reading returns the active preset; writing applies it via the view model.
    private var presetSelection: Binding<VectorizationPreset?> {
        Binding(
            get: { viewModel.selectedPreset },
            set: { newValue in
                if let preset = newValue {
                    viewModel.applyPreset(preset)
                } else {
                    viewModel.selectedPreset = nil
                }
            }
        )
    }

    private var bwThresholdDouble: Binding<Double> {
        Binding(
            get: { Double(viewModel.settings.bwThreshold) },
            set: { viewModel.settings.bwThreshold = Int($0) }
        )
    }

    private func stepperRow(_ title: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        Stepper(value: value, in: range) {
            LabeledContent(title, value: "\(value.wrappedValue)")
        }
    }

    private func sliderRow(_ title: String, value: Binding<Double>, range: ClosedRange<Double>, format: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            LabeledContent(title, value: String(format: format, value.wrappedValue))
            Slider(value: value, in: range)
        }
    }
}
