#if DEBUG
import UIKit

/// In-memory `BurstImageLoading` double for unit tests and SwiftUI
/// previews. Compiled only into Debug builds, never Release.
final class FakeImageLoader: BurstImageLoading {
    var imagesByFrameID: [String: UIImage] = [:]
    var errorToThrow: Error?

    private(set) var requestedFrameIDs: [String] = []

    init(imagesByFrameID: [String: UIImage] = [:]) {
        self.imagesByFrameID = imagesByFrameID
    }

    func loadImage(forFrameID frameID: String, targetSize: CGSize) async throws -> UIImage {
        requestedFrameIDs.append(frameID)
        if let errorToThrow {
            throw errorToThrow
        }
        guard let image = imagesByFrameID[frameID] else {
            throw BurstLibraryError.frameNotFound(frameID)
        }
        return image
    }
}
#endif
