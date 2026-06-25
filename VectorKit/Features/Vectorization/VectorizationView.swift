import SwiftUI
import UniformTypeIdentifiers

struct VectorizationView: View {
    @ObservedObject var viewModel: VectorizationViewModel

    var body: some View {
        NavigationSplitView {
            SettingsPanelView(viewModel: viewModel)
                .navigationSplitViewColumnWidth(min: 260, ideal: 300, max: 360)
        } detail: {
            PreviewView(viewModel: viewModel)
        }
        .navigationTitle("VectorKit")
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button {
                    viewModel.openImage()
                } label: {
                    Label("Open Image", systemImage: "photo.badge.plus")
                }

                Button {
                    viewModel.resetSettings()
                } label: {
                    Label("Reset", systemImage: "arrow.counterclockwise")
                }
                .disabled(!viewModel.hasImage)

                Button {
                    viewModel.exportSVG()
                } label: {
                    Label("Export SVG", systemImage: "square.and.arrow.up")
                }
                .disabled(!viewModel.canExport)
            }
        }
        .onDrop(of: [.fileURL, .image], isTargeted: nil) { providers in
            handleDrop(providers)
        }
    }

    private func handleDrop(_ providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first else { return false }

        if provider.canLoadObject(ofClass: URL.self) {
            _ = provider.loadObject(ofClass: URL.self) { url, _ in
                guard let url else { return }
                Task { @MainActor in viewModel.importImage(from: url) }
            }
            return true
        }

        if provider.hasItemConformingToTypeIdentifier(UTType.image.identifier) {
            provider.loadDataRepresentation(forTypeIdentifier: UTType.image.identifier) { data, _ in
                guard let data else { return }
                Task { @MainActor in viewModel.importImage(from: data) }
            }
            return true
        }

        return false
    }
}
