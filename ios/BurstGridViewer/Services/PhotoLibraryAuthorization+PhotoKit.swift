import Photos

/// Split out from `PhotoKitBurstLibrary` so this mapping - the one part of
/// the PhotoKit integration that doesn't require an actual photo library to
/// exercise - can be unit tested directly.
extension PhotoLibraryAuthorization {
    init(_ status: PHAuthorizationStatus) {
        switch status {
        case .notDetermined:
            self = .notDetermined
        case .restricted:
            self = .restricted
        case .denied:
            self = .denied
        case .limited:
            self = .limited
        case .authorized:
            self = .authorized
        @unknown default:
            self = .denied
        }
    }
}
