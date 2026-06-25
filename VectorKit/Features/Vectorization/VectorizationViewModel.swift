import AppKit
import SwiftUI

@MainActor
final class VectorizationViewModel: ObservableObject {

    @Published private(set) var state: VectorizationState = .empty
    @Published private(set) var importedImage: ImportedImage?
    @Published private(set) var result: VectorizedResult?

    /// Currently selected preset (nil once the user manually edits a setting).
    @Published var selectedPreset: VectorizationPreset?

    /// Editing any setting reschedules a debounced vectorization run.
    @Published var settings: VectorizationSettings = .default {
        didSet {
            guard settings != oldValue else { return }
            // Manual edits clear the active preset. Defer the mutation so we don't publish a
            // change to `selectedPreset` synchronously inside a SwiftUI view update (the binding
            // write that mutated `settings` may itself be happening during an update).
            if !isApplyingPreset, selectedPreset != nil {
                Task { @MainActor in self.selectedPreset = nil }
            }
            scheduleVectorization()
        }
    }

    /// True only while `applyPreset` is assigning settings, so the manual-edit path
    /// (which clears `selectedPreset`) doesn't fire for preset-driven changes.
    private var isApplyingPreset = false

    private let service: VectorizationService
    private var debounceTask: Task<Void, Never>?
    private var runTask: Task<Void, Never>?
    private let debounce: Duration = .milliseconds(350)

    init(service: VectorizationService) {
        self.service = service
    }

    var canExport: Bool {
        if case .success = state, result != nil { return true }
        return false
    }

    var hasImage: Bool { importedImage != nil }

    // MARK: - Import

    func openImage() {
        guard let url = ImageImportService.runOpenPanel() else { return }
        importImage(from: url)
    }

    func importImage(from url: URL) {
        do {
            let imported = try ImageImportService.load(from: url)
            setImported(imported)
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    func importImage(from data: Data, sourceURL: URL? = nil) {
        do {
            let imported = try ImageImportService.load(from: data, sourceURL: sourceURL)
            setImported(imported)
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    private func setImported(_ imported: ImportedImage) {
        importedImage = imported
        result = nil
        runVectorizationNow()
    }

    // MARK: - Settings

    func applyPreset(_ preset: VectorizationPreset) {
        selectedPreset = preset
        // Assigning settings triggers didSet → debounced run.
        isApplyingPreset = true
        settings = preset.settings
        isApplyingPreset = false
    }

    func resetSettings() {
        selectedPreset = nil
        settings = .default
    }

    // MARK: - Export

    func exportSVG() {
        guard let svg = result?.svg else { return }
        let name = importedImage?.suggestedExportName ?? "Untitled"
        do {
            try ExportService.saveSVG(svg, suggestedName: name)
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    // MARK: - Vectorization scheduling

    private func scheduleVectorization() {
        guard importedImage != nil else { return }
        debounceTask?.cancel()
        debounceTask = Task { [weak self, debounce] in
            try? await Task.sleep(for: debounce)
            guard !Task.isCancelled else { return }
            self?.runVectorizationNow()
        }
    }

    private func runVectorizationNow() {
        guard let image = importedImage?.image else { return }
        debounceTask?.cancel()
        runTask?.cancel()

        let snapshot = settings
        state = .loading

        runTask = Task { [weak self, service] in
            do {
                let svg = try await service.vectorize(image: image, settings: snapshot)
                guard !Task.isCancelled else { return }
                self?.result = VectorizedResult(svg: svg, settings: snapshot)
                self?.state = .success
            } catch is CancellationError {
                // A newer run superseded this one; leave state to the newer run.
            } catch {
                guard !Task.isCancelled else { return }
                self?.state = .error(error.localizedDescription)
            }
        }
    }
}
