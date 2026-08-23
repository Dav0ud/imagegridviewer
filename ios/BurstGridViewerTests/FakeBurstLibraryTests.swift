import XCTest
@testable import BurstGridViewer

/// Exercises the fake itself, so later view model tests can rely on its
/// documented behavior without re-verifying it every time.
final class FakeBurstLibraryTests: XCTestCase {
    func testFetchBurstsReturnsConfiguredBursts() async throws {
        let burst = Burst(id: "burst-1", frames: [])
        let fake = FakeBurstLibrary(burstsToReturn: [burst])

        let result = try await fake.fetchBursts()

        XCTAssertEqual(result, [burst])
        XCTAssertEqual(fake.fetchBurstsCallCount, 1)
    }

    func testFetchBurstsThrowsConfiguredError() async {
        let fake = FakeBurstLibrary()
        fake.errorToThrow = BurstLibraryError.loadingFailed(reason: "boom")

        await XCTAssertThrowsErrorAsync(try await fake.fetchBursts()) { error in
            XCTAssertEqual(error as? BurstLibraryError, .loadingFailed(reason: "boom"))
        }
    }

    func testRequestAuthorizationGrantsConfiguredStatusAndUpdatesCurrentStatus() async {
        let fake = FakeBurstLibrary(authorizationStatus: .notDetermined)
        fake.authorizationToGrantOnRequest = .authorized

        let result = await fake.requestAuthorization()

        XCTAssertEqual(result, .authorized)
        XCTAssertEqual(fake.authorizationStatus, .authorized)
        XCTAssertEqual(fake.requestAuthorizationCallCount, 1)
    }
}

/// `XCTAssertThrowsError` has no async overload in XCTest, so this small
/// helper awaits the expression before asserting on the thrown error.
func XCTAssertThrowsErrorAsync<T>(
    _ expression: @autoclosure () async throws -> T,
    file: StaticString = #filePath,
    line: UInt = #line,
    _ errorHandler: (Error) -> Void = { _ in }
) async {
    do {
        _ = try await expression()
        XCTFail("Expected an error to be thrown", file: file, line: line)
    } catch {
        errorHandler(error)
    }
}
