import CoreGraphics
import XCTest
@testable import BurstGridViewer

final class SyncedZoomPanGeometryTests: XCTestCase {
    private let accuracy: CGFloat = 0.0001

    // MARK: - zoomed(_:by:anchor:)

    func testZoomingInAroundCenterShrinksRectSymmetrically() {
        let result = SyncedZoomPanGeometry.zoomed(.full, by: 2, anchor: CGPoint(x: 0.5, y: 0.5))

        XCTAssertEqual(result.width, 0.5, accuracy: accuracy)
        XCTAssertEqual(result.height, 0.5, accuracy: accuracy)
        XCTAssertEqual(result.x, 0.25, accuracy: accuracy)
        XCTAssertEqual(result.y, 0.25, accuracy: accuracy)
    }

    func testZoomingInAroundTopLeftKeepsTopLeftCornerFixed() {
        let result = SyncedZoomPanGeometry.zoomed(.full, by: 2, anchor: CGPoint(x: 0, y: 0))

        XCTAssertEqual(result.width, 0.5, accuracy: accuracy)
        XCTAssertEqual(result.height, 0.5, accuracy: accuracy)
        XCTAssertEqual(result.x, 0, accuracy: accuracy)
        XCTAssertEqual(result.y, 0, accuracy: accuracy)
    }

    func testZoomAnchorPointStaysUnderAnchorAfterZooming() {
        // The image-space point under an arbitrary anchor should be
        // unchanged by the zoom, which is the whole point of anchoring.
        let start = NormalizedRect(x: 0.2, y: 0.3, width: 0.6, height: 0.4)
        let anchor = CGPoint(x: 0.25, y: 0.75)
        let anchorInImageSpaceBefore = CGPoint(
            x: start.x + anchor.x * start.width,
            y: start.y + anchor.y * start.height
        )

        let result = SyncedZoomPanGeometry.zoomed(start, by: 1.5, anchor: anchor)
        let anchorInImageSpaceAfter = CGPoint(
            x: result.x + anchor.x * result.width,
            y: result.y + anchor.y * result.height
        )

        XCTAssertEqual(anchorInImageSpaceAfter.x, anchorInImageSpaceBefore.x, accuracy: accuracy)
        XCTAssertEqual(anchorInImageSpaceAfter.y, anchorInImageSpaceBefore.y, accuracy: accuracy)
    }

    func testZoomingInIsClampedToMaxScale() {
        let result = SyncedZoomPanGeometry.zoomed(.full, by: 1000, anchor: CGPoint(x: 0.5, y: 0.5))

        let minSize = 1 / SyncedZoomPanGeometry.maxScale
        XCTAssertEqual(result.width, minSize, accuracy: accuracy)
        XCTAssertEqual(result.height, minSize, accuracy: accuracy)
    }

    func testZoomingOutIsClampedToTheFullImage() {
        let alreadyZoomedIn = NormalizedRect(x: 0.4, y: 0.4, width: 0.2, height: 0.2)

        let result = SyncedZoomPanGeometry.zoomed(alreadyZoomedIn, by: 0.01, anchor: CGPoint(x: 0.5, y: 0.5))

        XCTAssertEqual(result.width, 1, accuracy: accuracy)
        XCTAssertEqual(result.height, 1, accuracy: accuracy)
        XCTAssertEqual(result.x, 0, accuracy: accuracy)
        XCTAssertEqual(result.y, 0, accuracy: accuracy)
    }

    func testZoomNearImageEdgeClampsOriginRatherThanOverflowing() {
        // Anchored near the right/bottom edge, zooming in must not push the
        // rect's origin (or far edge) outside the unit square.
        let start = NormalizedRect(x: 0.7, y: 0.7, width: 0.3, height: 0.3)

        let result = SyncedZoomPanGeometry.zoomed(start, by: 2, anchor: CGPoint(x: 1, y: 1))

        XCTAssertGreaterThanOrEqual(result.x, 0)
        XCTAssertGreaterThanOrEqual(result.y, 0)
        XCTAssertLessThanOrEqual(result.maxX, 1 + accuracy)
        XCTAssertLessThanOrEqual(result.maxY, 1 + accuracy)
    }

    func testNonPositiveOrNonFiniteFactorIsANoOp() {
        let start = NormalizedRect(x: 0.1, y: 0.2, width: 0.5, height: 0.4)

        XCTAssertEqual(SyncedZoomPanGeometry.zoomed(start, by: 0, anchor: .zero), start)
        XCTAssertEqual(SyncedZoomPanGeometry.zoomed(start, by: -1, anchor: .zero), start)
        XCTAssertEqual(SyncedZoomPanGeometry.zoomed(start, by: .nan, anchor: .zero), start)
    }

    // MARK: - panned(_:translation:viewSize:)

    func testPanningTranslatesOppositeTheDragDirection() {
        let start = NormalizedRect(x: 0.4, y: 0.4, width: 0.2, height: 0.2)
        let viewSize = CGSize(width: 200, height: 200)

        // Dragging right/down by half the view width should reveal content
        // to the left/above, moving the visible rect's origin left/up.
        let result = SyncedZoomPanGeometry.panned(start, translation: CGSize(width: 100, height: 100), viewSize: viewSize)

        XCTAssertEqual(result.x, 0.3, accuracy: accuracy)
        XCTAssertEqual(result.y, 0.3, accuracy: accuracy)
        XCTAssertEqual(result.width, start.width, accuracy: accuracy)
        XCTAssertEqual(result.height, start.height, accuracy: accuracy)
    }

    func testPanningIsClampedToImageBounds() {
        let start = NormalizedRect(x: 0.05, y: 0.9, width: 0.2, height: 0.1)
        let viewSize = CGSize(width: 100, height: 100)

        // Drag far to the right and down: x would go negative, y would
        // overflow past the bottom edge, without clamping.
        let result = SyncedZoomPanGeometry.panned(start, translation: CGSize(width: 1000, height: -1000), viewSize: viewSize)

        XCTAssertEqual(result.x, 0, accuracy: accuracy)
        XCTAssertEqual(result.y, 1 - start.height, accuracy: accuracy)
    }

    func testPanningDoesNotChangeZoomLevel() {
        let start = NormalizedRect(x: 0.3, y: 0.3, width: 0.4, height: 0.25)

        let result = SyncedZoomPanGeometry.panned(start, translation: CGSize(width: 10, height: -5), viewSize: CGSize(width: 300, height: 200))

        XCTAssertEqual(result.width, start.width, accuracy: accuracy)
        XCTAssertEqual(result.height, start.height, accuracy: accuracy)
    }

    func testPanningWithZeroViewSizeIsANoOp() {
        let start = NormalizedRect(x: 0.3, y: 0.3, width: 0.4, height: 0.25)

        let result = SyncedZoomPanGeometry.panned(start, translation: CGSize(width: 50, height: 50), viewSize: .zero)

        XCTAssertEqual(result, start)
    }
}
