import UIKit
import XCTest
@testable import BurstGridViewer

final class FakeImageLoaderTests: XCTestCase {
    func testLoadImageReturnsConfiguredImageAndRecordsTheRequest() async throws {
        let image = UIImage()
        let fake = FakeImageLoader(imagesByFrameID: ["frame-1": image])

        let result = try await fake.loadImage(forFrameID: "frame-1", targetSize: CGSize(width: 100, height: 100))

        XCTAssertTrue(result === image)
        XCTAssertEqual(fake.requestedFrameIDs, ["frame-1"])
    }

    func testLoadImageThrowsFrameNotFoundForUnknownFrame() async {
        let fake = FakeImageLoader()

        await XCTAssertThrowsErrorAsync(
            try await fake.loadImage(forFrameID: "missing", targetSize: .zero)
        ) { error in
            XCTAssertEqual(error as? BurstLibraryError, .frameNotFound("missing"))
        }
    }

    func testLoadImageThrowsConfiguredErrorOverridingMissingFrameLookup() async {
        let fake = FakeImageLoader()
        fake.errorToThrow = BurstLibraryError.loadingFailed(reason: "network")

        await XCTAssertThrowsErrorAsync(
            try await fake.loadImage(forFrameID: "missing", targetSize: .zero)
        ) { error in
            XCTAssertEqual(error as? BurstLibraryError, .loadingFailed(reason: "network"))
        }
    }
}
