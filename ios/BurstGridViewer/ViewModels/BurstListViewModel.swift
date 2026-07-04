import Observation

/// Drives the burst-browsing screen: requesting Photos permission if
/// needed, then fetching and holding the list of bursts.
@MainActor
@Observable
final class BurstListViewModel {
    enum Phase: Equatable {
        case notRequested
        case loading
        /// Access hasn't been (fully) granted; `status` says why, so the
        /// view can offer the right next step (request vs. open Settings).
        case awaitingPermission(PhotoLibraryAuthorization)
        case loaded([Burst])
        case empty
        case failedToLoad(String)
    }

    private(set) var phase: Phase = .notRequested

    private let library: BurstLibraryProviding

    init(library: BurstLibraryProviding) {
        self.library = library
    }

    /// Call once when the screen appears. Requests permission if it
    /// hasn't been asked for yet, otherwise loads (or reports why it
    /// can't).
    func onAppear() async {
        switch library.authorizationStatus {
        case .notDetermined:
            await requestAccessAndLoad()
        case .authorized, .limited:
            await load()
        case .denied, .restricted:
            phase = .awaitingPermission(library.authorizationStatus)
        }
    }

    /// Prompts for photo library access, then loads if it was granted.
    func requestAccessAndLoad() async {
        let status = await library.requestAuthorization()
        if status.canReadLibrary {
            await load()
        } else {
            phase = .awaitingPermission(status)
        }
    }

    /// Re-fetches the burst list, e.g. from pull-to-refresh.
    func reload() async {
        await load()
    }

    private func load() async {
        phase = .loading
        do {
            let bursts = try await library.fetchBursts()
            phase = bursts.isEmpty ? .empty : .loaded(bursts)
        } catch {
            phase = .failedToLoad(error.localizedDescription)
        }
    }
}
