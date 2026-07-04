import XCTest
@testable import BurstGridViewer

/// Smoke test confirming the test target is wired up and can import the app
/// module. Real feature tests land alongside their implementation commits.
final class BurstGridViewerTests: XCTestCase {
    func testTestTargetCanImportApp() {
        let view = ContentView()
        XCTAssertNotNil(view.body)
    }
}
