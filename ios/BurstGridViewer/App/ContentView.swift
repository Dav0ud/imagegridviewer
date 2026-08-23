import SwiftUI

/// Root view: browse bursts, then drill into a synced zoom/pan grid for
/// whichever one is selected.
struct ContentView: View {
    let library: BurstLibraryProviding
    let imageLoader: BurstImageLoading

    @State private var path: [Burst] = []

    var body: some View {
        NavigationStack(path: $path) {
            BurstListView(library: library, imageLoader: imageLoader) { burst in
                path.append(burst)
            }
            .navigationDestination(for: Burst.self) { burst in
                BurstGridView(burst: burst, imageLoader: imageLoader)
            }
        }
    }
}

#Preview {
    ContentView(
        library: FakeBurstLibrary(authorizationStatus: .authorized, burstsToReturn: []),
        imageLoader: FakeImageLoader()
    )
}
