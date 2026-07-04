import UIKit

/// Abstraction over loading pixel data for a burst frame, so grid view
/// models can be unit tested against a fake without touching PhotoKit.
protocol BurstImageLoading {
    /// Loads the image for the frame with the given identifier, sized to
    /// roughly fit `targetSize` (in points) for the grid cell displaying it.
    func loadImage(forFrameID frameID: String, targetSize: CGSize) async throws -> UIImage
}
