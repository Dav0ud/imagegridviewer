import CoreGraphics
import XCTest
@testable import BurstGridViewer

final class BurstTests: XCTestCase {
    private func makeFrame(id: String, isFavorite: Bool = false) -> BurstFrame {
        BurstFrame(id: id, creationDate: nil, pixelSize: CGSize(width: 4032, height: 3024), isFavorite: isFavorite)
    }

    func testFrameCountMatchesNumberOfFrames() {
        let burst = Burst(id: "burst-1", frames: [makeFrame(id: "a"), makeFrame(id: "b"), makeFrame(id: "c")])

        XCTAssertEqual(burst.frameCount, 3)
    }

    func testRepresentativeFrameIsTheFavoriteWhenOneExists() {
        let favorite = makeFrame(id: "b", isFavorite: true)
        let burst = Burst(id: "burst-1", frames: [makeFrame(id: "a"), favorite, makeFrame(id: "c")])

        XCTAssertEqual(burst.representativeFrame, favorite)
    }

    func testRepresentativeFrameFallsBackToFirstFrameWhenNoFavorite() {
        let first = makeFrame(id: "a")
        let burst = Burst(id: "burst-1", frames: [first, makeFrame(id: "b"), makeFrame(id: "c")])

        XCTAssertEqual(burst.representativeFrame, first)
    }

    func testRepresentativeFrameIsNilForAnEmptyBurst() {
        let burst = Burst(id: "burst-1", frames: [])

        XCTAssertNil(burst.representativeFrame)
    }
}
