import CoreGraphics
import XCTest
@testable import BurstGridViewer

@MainActor
final class BurstGridViewModelTests: XCTestCase {
    private func makeFrames(count: Int) -> [BurstFrame] {
        (0..<count).map {
            BurstFrame(id: "f\($0)", creationDate: nil, pixelSize: CGSize(width: 100, height: 100), isFavorite: false)
        }
    }

    func testFramesOnCurrentPageReturnsTheFirstPageByDefault() {
        let burst = Burst(id: "b", frames: makeFrames(count: 10))
        let viewModel = BurstGridViewModel(burst: burst, pageSize: .four)

        XCTAssertEqual(viewModel.framesOnCurrentPage.map(\.id), ["f0", "f1", "f2", "f3"])
    }

    func testPageCountRoundsUpForAPartialLastPage() {
        let burst = Burst(id: "b", frames: makeFrames(count: 10))
        let viewModel = BurstGridViewModel(burst: burst, pageSize: .four)

        XCTAssertEqual(viewModel.pageCount, 3)
    }

    func testPageCountIsOneEvenForAnEmptyBurst() {
        let burst = Burst(id: "b", frames: [])
        let viewModel = BurstGridViewModel(burst: burst, pageSize: .four)

        XCTAssertEqual(viewModel.pageCount, 1)
        XCTAssertEqual(viewModel.framesOnCurrentPage, [])
    }

    func testGoToNextPageAdvancesAndReturnsTheRemainingFrames() {
        let burst = Burst(id: "b", frames: makeFrames(count: 10))
        let viewModel = BurstGridViewModel(burst: burst, pageSize: .four)

        viewModel.goToNextPage()
        viewModel.goToNextPage()

        XCTAssertEqual(viewModel.pageIndex, 2)
        XCTAssertEqual(viewModel.framesOnCurrentPage.map(\.id), ["f8", "f9"])
    }

    func testGoToNextPageDoesNotAdvancePastTheLastPage() {
        let burst = Burst(id: "b", frames: makeFrames(count: 4))
        let viewModel = BurstGridViewModel(burst: burst, pageSize: .four)

        viewModel.goToNextPage()

        XCTAssertEqual(viewModel.pageIndex, 0)
    }

    func testGoToPreviousPageDoesNotGoBelowZero() {
        let burst = Burst(id: "b", frames: makeFrames(count: 10))
        let viewModel = BurstGridViewModel(burst: burst, pageSize: .four)

        viewModel.goToPreviousPage()

        XCTAssertEqual(viewModel.pageIndex, 0)
    }

    func testChangingPageSizeResetsToTheFirstPage() {
        let burst = Burst(id: "b", frames: makeFrames(count: 10))
        let viewModel = BurstGridViewModel(burst: burst, pageSize: .four)
        viewModel.goToNextPage()

        viewModel.setPageSize(.six)

        XCTAssertEqual(viewModel.pageIndex, 0)
        XCTAssertEqual(viewModel.pageSize, .six)
    }

    func testSettingTheSamePageSizeDoesNotResetTheCurrentPage() {
        let burst = Burst(id: "b", frames: makeFrames(count: 10))
        let viewModel = BurstGridViewModel(burst: burst, pageSize: .four)
        viewModel.goToNextPage()

        viewModel.setPageSize(.four)

        XCTAssertEqual(viewModel.pageIndex, 1)
    }

    func testNavigatingPagesResetsZoomAndPan() {
        let burst = Burst(id: "b", frames: makeFrames(count: 10))
        let viewModel = BurstGridViewModel(burst: burst, pageSize: .four)
        viewModel.zoomPanState.zoom(by: 2, anchor: CGPoint(x: 0.5, y: 0.5))
        XCTAssertNotEqual(viewModel.zoomPanState.visibleRect, .full)

        viewModel.goToNextPage()

        XCTAssertEqual(viewModel.zoomPanState.visibleRect, .full)
    }

    func testChangingPageSizeResetsZoomAndPan() {
        let burst = Burst(id: "b", frames: makeFrames(count: 10))
        let viewModel = BurstGridViewModel(burst: burst, pageSize: .four)
        viewModel.zoomPanState.zoom(by: 2, anchor: CGPoint(x: 0.5, y: 0.5))

        viewModel.setPageSize(.nine)

        XCTAssertEqual(viewModel.zoomPanState.visibleRect, .full)
    }

    func testPageSizeColumnsFormARoughlySquareGrid() {
        XCTAssertEqual(BurstGridViewModel.PageSize.four.columns, 2)
        XCTAssertEqual(BurstGridViewModel.PageSize.six.columns, 3)
        XCTAssertEqual(BurstGridViewModel.PageSize.nine.columns, 3)
        XCTAssertEqual(BurstGridViewModel.PageSize.ten.columns, 4)
    }
}
