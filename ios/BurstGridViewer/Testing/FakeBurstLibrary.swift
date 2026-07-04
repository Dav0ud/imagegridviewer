#if DEBUG
/// In-memory `BurstLibraryProviding` double for unit tests and SwiftUI
/// previews. Compiled only into Debug builds, never Release.
final class FakeBurstLibrary: BurstLibraryProviding {
    var authorizationStatus: PhotoLibraryAuthorization
    /// What `requestAuthorization()` transitions `authorizationStatus` to.
    var authorizationToGrantOnRequest: PhotoLibraryAuthorization
    var burstsToReturn: [Burst] = []
    var errorToThrow: Error?

    private(set) var requestAuthorizationCallCount = 0
    private(set) var fetchBurstsCallCount = 0

    init(
        authorizationStatus: PhotoLibraryAuthorization = .notDetermined,
        burstsToReturn: [Burst] = []
    ) {
        self.authorizationStatus = authorizationStatus
        self.authorizationToGrantOnRequest = authorizationStatus
        self.burstsToReturn = burstsToReturn
    }

    func requestAuthorization() async -> PhotoLibraryAuthorization {
        requestAuthorizationCallCount += 1
        authorizationStatus = authorizationToGrantOnRequest
        return authorizationStatus
    }

    func fetchBursts() async throws -> [Burst] {
        fetchBurstsCallCount += 1
        if let errorToThrow {
            throw errorToThrow
        }
        return burstsToReturn
    }
}
#endif
