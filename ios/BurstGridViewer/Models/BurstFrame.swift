import CoreGraphics
import Foundation

/// One photo within a burst sequence.
struct BurstFrame: Identifiable, Equatable {
    /// The underlying `PHAsset.localIdentifier`.
    let id: String
    let creationDate: Date?
    let pixelSize: CGSize
    /// Whether Photos already marked this frame as the "best" pick in the
    /// burst (`PHAsset.isFavorite` / auto-pick within the burst).
    let isFavorite: Bool
}
