import SwiftUI

@main
struct VectorKitApp: App {
    @StateObject private var viewModel = VectorizationViewModel(service: .makeDefault())

    var body: some Scene {
        WindowGroup {
            VectorizationView(viewModel: viewModel)
                .frame(minWidth: 900, minHeight: 560)
        }
        .windowToolbarStyle(.unified)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Open Image…") { viewModel.openImage() }
                    .keyboardShortcut("o", modifiers: .command)
            }
            CommandGroup(after: .saveItem) {
                Button("Export SVG…") { viewModel.exportSVG() }
                    .keyboardShortcut("e", modifiers: .command)
                    .disabled(!viewModel.canExport)
            }
        }
    }
}
