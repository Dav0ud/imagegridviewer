import CoreGraphics
import Foundation
import Photos

/// PhotoKit-backed `BurstLibraryProviding`. An actor because PHAsset
/// fetches are synchronous, blocking calls into the Photos database and
/// should not run on the caller's (often main-actor) executor.
///
/// This type talks to real system APIs that XCTest can't fake (PHAsset and
/// PHFetchResult have no public initializers), so it isn't unit tested
/// directly - it's covered by the manual testing checklist in
/// ios/README.md instead. `PhotoLibraryAuthorization.init(_:)` above,
/// which contains the only nontrivial logic here, is unit tested.
actor PhotoKitBurstLibrary: BurstLibraryProviding {
    private static let accessLevel: PHAccessLevel = .readWrite

    nonisolated var authorizationStatus: PhotoLibraryAuthorization {
        PhotoLibraryAuthorization(PHPhotoLibrary.authorizationStatus(for: Self.accessLevel))
    }

    func requestAuthorization() async -> PhotoLibraryAuthorization {
        let status = await PHPhotoLibrary.requestAuthorization(for: Self.accessLevel)
        return PhotoLibraryAuthorization(status)
    }

    func fetchBursts() async throws -> [Burst] {
        // The "Bursts" smart album holds exactly one representative asset
        // per burst (the one Photos auto-picked), which is a much cheaper
        // way to discover every burst than scanning the whole library.
        let burstAlbums = PHAssetCollection.fetchAssetCollections(
            with: .smartAlbum,
            subtype: .smartAlbumBursts,
            options: nil
        )
        guard let burstsAlbum = burstAlbums.firstObject else {
            return []
        }

        let representativeAssetOptions = PHFetchOptions()
        representativeAssetOptions.sortDescriptors = [
            NSSortDescriptor(key: #keyPath(PHAsset.creationDate), ascending: false)
        ]
        let representativeAssets = PHAsset.fetchAssets(in: burstsAlbum, options: representativeAssetOptions)

        var bursts: [Burst] = []
        representativeAssets.enumerateObjects { representative, _, _ in
            guard let burstIdentifier = representative.burstIdentifier else { return }
            if let burst = Self.fetchBurst(withIdentifier: burstIdentifier) {
                bursts.append(burst)
            }
        }
        return bursts
    }

    /// Fetches every frame sharing `burstIdentifier`, including the ones
    /// Photos would otherwise hide because they weren't auto-picked.
    private static func fetchBurst(withIdentifier burstIdentifier: String) -> Burst? {
        let frameOptions = PHFetchOptions()
        frameOptions.includeAllBurstAssets = true
        frameOptions.sortDescriptors = [NSSortDescriptor(key: #keyPath(PHAsset.creationDate), ascending: true)]
        let frameAssets = PHAsset.fetchAssets(withBurstIdentifier: burstIdentifier, options: frameOptions)

        var frames: [BurstFrame] = []
        frameAssets.enumerateObjects { asset, _, _ in
            frames.append(
                BurstFrame(
                    id: asset.localIdentifier,
                    creationDate: asset.creationDate,
                    pixelSize: CGSize(width: CGFloat(asset.pixelWidth), height: CGFloat(asset.pixelHeight)),
                    isFavorite: asset.isFavorite
                )
            )
        }

        guard !frames.isEmpty else { return nil }
        return Burst(id: burstIdentifier, frames: frames)
    }
}
