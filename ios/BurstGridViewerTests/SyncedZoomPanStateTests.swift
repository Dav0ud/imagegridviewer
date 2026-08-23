import CoreGraphics
import XCTest
@testable import BurstGridViewer

final class SyncedZoomPanStateTests: XCTestCase {
    func testInitialStateShowsTheFullImage() {
        let state = SyncedZoomPanState()

        XCTAssertEqual(state.visibleRect, .full)
    }

    func testZoomDelegatesToGeometryAndUpdatesVisibleRect() {
        let state = SyncedZoomPanState()
        let anchor = CGPoint(x: 0.5, y: 0.5)

        state.zoom(by: 2, anchor: anchor)

        let expected = SyncedZoomPanGeometry.zoomed(.full, by: 2, anchor: anchor)
        XCTAssertEqual(state.visibleRect, expected)
    }

    func testPanDelegatesToGeometryAndUpdatesVisibleRect() {
        let state = SyncedZoomPanState()
        state.zoom(by: 2, anchor: CGPoint(x: 0.5, y: 0.5))
        let rectBeforePan = state.visibleRect
        let translation = CGSize(width: 20, height: -10)
        let viewSize = CGSize(width: 300, height: 300)

        state.pan(translation: translation, viewSize: viewSize)

        let expected = SyncedZoomPanGeometry.panned(rectBeforePan, translation: translation, viewSize: viewSize)
        XCTAssertEqual(state.visibleRect, expected)
    }

    func testResetRestoresTheFullImageAfterZoomingAndPanning() {
        let state = SyncedZoomPanState()
        state.zoom(by: 4, anchor: CGPoint(x: 0.2, y: 0.8))
        state.pan(translation: CGSize(width: 15, height: 15), viewSize: CGSize(width: 200, height: 200))
        XCTAssertNotEqual(state.visibleRect, .full)

        state.reset()

        XCTAssertEqual(state.visibleRect, .full)
    }
}
