import Photos
import XCTest
@testable import BurstGridViewer

/// `PHAuthorizationStatus` cases can be constructed directly without any
/// real photo library access, so this mapping - the only nontrivial logic
/// in the PhotoKit integration - can be unit tested even though the
/// PhotoKit-backed types themselves can't be.
final class PhotoLibraryAuthorizationPhotoKitMappingTests: XCTestCase {
    func testMapsEachKnownStatusToTheExpectedCase() {
        XCTAssertEqual(PhotoLibraryAuthorization(.notDetermined), .notDetermined)
        XCTAssertEqual(PhotoLibraryAuthorization(.restricted), .restricted)
        XCTAssertEqual(PhotoLibraryAuthorization(.denied), .denied)
        XCTAssertEqual(PhotoLibraryAuthorization(.limited), .limited)
        XCTAssertEqual(PhotoLibraryAuthorization(.authorized), .authorized)
    }

    func testCanReadLibraryIsTrueOnlyForAuthorizedOrLimited() {
        XCTAssertFalse(PhotoLibraryAuthorization(.notDetermined).canReadLibrary)
        XCTAssertFalse(PhotoLibraryAuthorization(.restricted).canReadLibrary)
        XCTAssertFalse(PhotoLibraryAuthorization(.denied).canReadLibrary)
        XCTAssertTrue(PhotoLibraryAuthorization(.limited).canReadLibrary)
        XCTAssertTrue(PhotoLibraryAuthorization(.authorized).canReadLibrary)
    }
}
