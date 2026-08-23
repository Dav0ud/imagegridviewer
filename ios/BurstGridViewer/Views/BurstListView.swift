import SwiftUI

/// Browses every burst in the user's photo library.
struct BurstListView: View {
    @State private var viewModel: BurstListViewModel
    private let imageLoader: BurstImageLoading
    private let onSelectBurst: (Burst) -> Void

    init(
        library: BurstLibraryProviding,
        imageLoader: BurstImageLoading,
        onSelectBurst: @escaping (Burst) -> Void
    ) {
        _viewModel = State(wrappedValue: BurstListViewModel(library: library))
        self.imageLoader = imageLoader
        self.onSelectBurst = onSelectBurst
    }

    var body: some View {
        Group {
            switch viewModel.phase {
            case .notRequested, .loading:
                ProgressView("Looking for bursts…")
            case .awaitingPermission(let status):
                PermissionPromptView(status: status) {
                    Task { await viewModel.requestAccessAndLoad() }
                }
            case .empty:
                ContentUnavailableView(
                    "No Bursts Found",
                    systemImage: "square.stack.3d.up.slash",
                    description: Text(
                        "Press and hold the shutter button in Camera to capture a burst, then check back here."
                    )
                )
            case .failedToLoad(let message):
                ContentUnavailableView(
                    "Couldn't Load Bursts",
                    systemImage: "exclamationmark.triangle",
                    description: Text(message)
                )
            case .loaded(let bursts):
                List(bursts) { burst in
                    Button {
                        onSelectBurst(burst)
                    } label: {
                        BurstRow(burst: burst, imageLoader: imageLoader)
                    }
                    .buttonStyle(.plain)
                }
                .refreshable { await viewModel.reload() }
            }
        }
        .navigationTitle("Bursts")
        .task { await viewModel.onAppear() }
    }
}

private struct PermissionPromptView: View {
    let status: PhotoLibraryAuthorization
    let onRequestAccess: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label("Photo Access Needed", systemImage: "photo.on.rectangle.angled")
        } description: {
            Text(message)
        } actions: {
            if status == .notDetermined {
                Button("Allow Access", action: onRequestAccess)
            } else {
                Button("Open Settings", action: openSettings)
            }
        }
    }

    private var message: String {
        switch status {
        case .notDetermined:
            return "Burst Grid Viewer needs permission to read your photo library to find burst sequences."
        case .denied:
            return "Photo access was denied. Enable it in Settings to browse your bursts."
        case .restricted:
            return "Photo access is restricted on this device (e.g. by Screen Time)."
        case .authorized, .limited:
            return ""
        }
    }

    private func openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}

#Preview("Loaded") {
    NavigationStack {
        BurstListView(
            library: FakeBurstLibrary(
                authorizationStatus: .authorized,
                burstsToReturn: [
                    Burst(id: "1", frames: [
                        BurstFrame(id: "1-0", creationDate: .now, pixelSize: CGSize(width: 4032, height: 3024), isFavorite: true)
                    ])
                ]
            ),
            imageLoader: FakeImageLoader(),
            onSelectBurst: { _ in }
        )
    }
}

#Preview("Needs Permission") {
    NavigationStack {
        BurstListView(
            library: FakeBurstLibrary(authorizationStatus: .notDetermined),
            imageLoader: FakeImageLoader(),
            onSelectBurst: { _ in }
        )
    }
}
