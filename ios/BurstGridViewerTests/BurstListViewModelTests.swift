import CoreGraphics
import XCTest
@testable import BurstGridViewer

@MainActor
final class BurstListViewModelTests: XCTestCase {
    private func makeBurst(id: String) -> Burst {
        Burst(id: id, frames: [BurstFrame(id: "\(id)-0", creationDate: nil, pixelSize: CGSize(width: 100, height: 100), isFavorite: false)])
    }

    func testOnAppearLoadsBurstsWhenAlreadyAuthorized() async {
        let bursts = [makeBurst(id: "1"), makeBurst(id: "2")]
        let library = FakeBurstLibrary(authorizationStatus: .authorized, burstsToReturn: bursts)
        let viewModel = BurstListViewModel(library: library)

        await viewModel.onAppear()

        XCTAssertEqual(viewModel.phase, .loaded(bursts))
        XCTAssertEqual(library.requestAuthorizationCallCount, 0)
    }

    func testOnAppearLoadsBurstsWhenLimitedAccessIsGranted() async {
        let bursts = [makeBurst(id: "1")]
        let library = FakeBurstLibrary(authorizationStatus: .limited, burstsToReturn: bursts)
        let viewModel = BurstListViewModel(library: library)

        await viewModel.onAppear()

        XCTAssertEqual(viewModel.phase, .loaded(bursts))
    }

    func testOnAppearReportsEmptyWhenNoBurstsExist() async {
        let library = FakeBurstLibrary(authorizationStatus: .authorized, burstsToReturn: [])
        let viewModel = BurstListViewModel(library: library)

        await viewModel.onAppear()

        XCTAssertEqual(viewModel.phase, .empty)
    }

    func testOnAppearRequestsPermissionWhenNotYetDetermined() async {
        let library = FakeBurstLibrary(authorizationStatus: .notDetermined, burstsToReturn: [makeBurst(id: "1")])
        library.authorizationToGrantOnRequest = .authorized
        let viewModel = BurstListViewModel(library: library)

        await viewModel.onAppear()

        XCTAssertEqual(library.requestAuthorizationCallCount, 1)
        XCTAssertEqual(viewModel.phase, .loaded([makeBurst(id: "1")]))
    }

    func testOnAppearDoesNotFetchWhenPermissionRequestIsDenied() async {
        let library = FakeBurstLibrary(authorizationStatus: .notDetermined)
        library.authorizationToGrantOnRequest = .denied
        let viewModel = BurstListViewModel(library: library)

        await viewModel.onAppear()

        XCTAssertEqual(viewModel.phase, .awaitingPermission(.denied))
        XCTAssertEqual(library.fetchBurstsCallCount, 0)
    }

    func testOnAppearAsksForPermissionWithoutFetchingWhenAlreadyDenied() async {
        let library = FakeBurstLibrary(authorizationStatus: .denied)
        let viewModel = BurstListViewModel(library: library)

        await viewModel.onAppear()

        XCTAssertEqual(viewModel.phase, .awaitingPermission(.denied))
        XCTAssertEqual(library.requestAuthorizationCallCount, 0)
        XCTAssertEqual(library.fetchBurstsCallCount, 0)
    }

    func testOnAppearReportsRestrictedWithoutRequestingOrFetching() async {
        let library = FakeBurstLibrary(authorizationStatus: .restricted)
        let viewModel = BurstListViewModel(library: library)

        await viewModel.onAppear()

        XCTAssertEqual(viewModel.phase, .awaitingPermission(.restricted))
        XCTAssertEqual(library.requestAuthorizationCallCount, 0)
        XCTAssertEqual(library.fetchBurstsCallCount, 0)
    }

    func testLoadFailureSurfacesTheUnderlyingErrorMessage() async {
        let library = FakeBurstLibrary(authorizationStatus: .authorized)
        library.errorToThrow = BurstLibraryError.loadingFailed(reason: "Photos is unavailable")
        let viewModel = BurstListViewModel(library: library)

        await viewModel.onAppear()

        XCTAssertEqual(viewModel.phase, .failedToLoad("Photos is unavailable"))
    }

    func testReloadFetchesAgain() async {
        let library = FakeBurstLibrary(authorizationStatus: .authorized, burstsToReturn: [makeBurst(id: "1")])
        let viewModel = BurstListViewModel(library: library)
        await viewModel.onAppear()
        XCTAssertEqual(library.fetchBurstsCallCount, 1)

        await viewModel.reload()

        XCTAssertEqual(library.fetchBurstsCallCount, 2)
    }
}
