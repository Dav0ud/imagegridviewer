import Foundation

/// A group of photos captured as a single burst (`PHAsset.burstIdentifier`),
/// e.g. from holding down the shutter button.
/// `Hashable` so it can be used as a `NavigationStack` path element.
struct Burst: Identifiable, Hashable {
    /// The underlying `PHAsset.burstIdentifier`.
    let id: String
    /// Frames in capture order.
    let frames: [BurstFrame]

    var frameCount: Int { frames.count }

    /// The frame to show as the burst's thumbnail: Photos' own favorite
    /// pick if it made one, otherwise the first frame captured.
    var representativeFrame: BurstFrame? {
        frames.first { $0.isFavorite } ?? frames.first
    }
}
