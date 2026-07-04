import SwiftUI

@main
struct BurstGridViewerApp: App {
    private let library: BurstLibraryProviding = PhotoKitBurstLibrary()
    private let imageLoader: BurstImageLoading = PhotoKitImageLoader()

    var body: some Scene {
        WindowGroup {
            ContentView(library: library, imageLoader: imageLoader)
        }
    }
}
