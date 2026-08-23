import Photos
import UIKit

/// PhotoKit-backed `BurstImageLoading`, using `PHImageManager` to decode a
/// frame at (roughly) the size it'll actually be displayed at.
///
/// Like `PhotoKitBurstLibrary`, this depends on real PHAsset/PHImageManager
/// behavior that can't be faked in XCTest, so it's exercised via the manual
/// testing checklist in ios/README.md rather than a unit test.
actor PhotoKitImageLoader: BurstImageLoading {
    private let imageManager: PHImageManager

    init(imageManager: PHImageManager = .default()) {
        self.imageManager = imageManager
    }

    func loadImage(forFrameID frameID: String, targetSize: CGSize) async throws -> UIImage {
        guard let asset = PHAsset.fetchAssets(withLocalIdentifiers: [frameID], options: nil).firstObject else {
            throw BurstLibraryError.frameNotFound(frameID)
        }

        let scale = await MainActor.run { UIScreen.main.scale }
        let pixelTargetSize = CGSize(width: targetSize.width * scale, height: targetSize.height * scale)

        let options = PHImageRequestOptions()
        options.isNetworkAccessAllowed = true
        options.resizeMode = .exact
        // .highQualityFormat guarantees exactly one delivery of the result
        // handler (unlike .opportunistic, which can call back twice), which
        // is what makes it safe to resume the continuation exactly once.
        options.deliveryMode = .highQualityFormat

        return try await withCheckedThrowingContinuation { continuation in
            imageManager.requestImage(
                for: asset,
                targetSize: pixelTargetSize,
                contentMode: .aspectFit,
                options: options
            ) { image, info in
                if let error = info?[PHImageErrorKey] as? Error {
                    continuation.resume(throwing: BurstLibraryError.loadingFailed(reason: error.localizedDescription))
                    return
                }
                guard let image else {
                    continuation.resume(throwing: BurstLibraryError.loadingFailed(reason: "No image was returned for this frame."))
                    return
                }
                continuation.resume(returning: image)
            }
        }
    }
}
