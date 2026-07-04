/// Photos library access state, independent of PhotoKit's own
/// `PHAuthorizationStatus` so the rest of the app (and its tests) don't
/// need to import Photos or depend on the real photo library.
enum PhotoLibraryAuthorization: Equatable {
    case notDetermined
    case restricted
    case denied
    case limited
    case authorized

    /// Whether the app can currently read (at least some of) the photo
    /// library without prompting the user first.
    var canReadLibrary: Bool {
        switch self {
        case .authorized, .limited:
            return true
        case .notDetermined, .restricted, .denied:
            return false
        }
    }
}
