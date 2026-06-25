import SwiftUI

/// Main preview area: empty drop prompt, or original-vs-vectorized side by side with
/// loading / error overlays on the result pane.
struct PreviewView: View {
    @ObservedObject var viewModel: VectorizationViewModel

    var body: some View {
        Group {
            if let imported = viewModel.importedImage {
                HSplitView {
                    pane(title: "Original") {
                        Image(nsImage: imported.image)
                            .resizable()
                            .interpolation(.high)
                            .aspectRatio(contentMode: .fit)
                            .padding()
                    }

                    pane(title: "Vectorized") {
                        resultPane
                    }
                }
            } else {
                EmptyStateView { viewModel.openImage() }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder
    private var resultPane: some View {
        ZStack {
            if let result = viewModel.result {
                SVGImageView(svg: result.svg)
                    .padding(4)
            }

            switch viewModel.state {
            case .loading:
                Color(nsColor: .windowBackgroundColor).opacity(0.5)
                ProgressView("Vectorizing…")
            case .error(let message):
                ContentUnavailableView {
                    Label("Vectorization failed", systemImage: "exclamationmark.triangle")
                } description: {
                    Text(message)
                }
            case .empty, .success:
                EmptyView()
            }
        }
    }

    private func pane<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 0) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
            Divider()
            content()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(minWidth: 200)
    }
}

private struct EmptyStateView: View {
    let onOpen: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 56))
                .foregroundStyle(.tertiary)
            Text("Drop an image here")
                .font(.title2)
            Text("PNG, JPEG, HEIC or TIFF")
                .foregroundStyle(.secondary)
            Button("Open Image…", action: onOpen)
                .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .windowBackgroundColor))
    }
}
