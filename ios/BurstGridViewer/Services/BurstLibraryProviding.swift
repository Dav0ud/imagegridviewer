import Foundation

/// Errors surfaced by `BurstLibraryProviding` and `BurstImageLoading`
/// implementations.
enum BurstLibraryError: Error, Equatable {
    /// No asset with the given identifier exists in the library anymore
    /// (e.g. it was deleted after the burst list was fetched).
    case frameNotFound(String)
    /// The underlying Photos request failed; `reason` is a short,
    /// user-presentable description.
    case loadingFailed(reason: String)
}

extension BurstLibraryError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .frameNotFound:
            return "That photo could no longer be found in your library."
        case .loadingFailed(let reason):
            return reason
        }
    }
}

/// Abstraction over reading burst sequences from the Photos library, so
/// view models can be unit tested against a fake without touching
/// PhotoKit or requiring photo library access.
protocol BurstLibraryProviding {
    var authorizationStatus: PhotoLibraryAuthorization { get }

    /// Prompts the user for photo library access if needed, returning the
    /// resulting status. A no-op that just returns the current status if
    /// already determined.
    func requestAuthorization() async -> PhotoLibraryAuthorization

    /// Fetches every burst in the library, most recent first.
    func fetchBursts() async throws -> [Burst]
}
