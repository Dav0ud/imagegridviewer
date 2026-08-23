import Foundation
import Observation

/// Drives the burst grid screen: which frames are on screen at once, and
/// the zoom/pan state they all share.
@MainActor
@Observable
final class BurstGridViewModel {
    /// How many frames are visible at once. The grid always shows a whole
    /// page's worth of cells with no in-grid scrolling, so every visible
    /// frame can be compared side by side; `goToNextPage`/`goToPreviousPage`
    /// move between pages for bursts with more frames than fit on one.
    enum PageSize: Int, CaseIterable, Identifiable {
        case four = 4
        case six = 6
        case nine = 9
        case ten = 10

        var id: Int { rawValue }
        var label: String { "\(rawValue)" }

        /// Columns for a roughly-square grid of `rawValue` cells.
        var columns: Int { Int(ceil(sqrt(Double(rawValue)))) }
    }

    let burst: Burst
    let zoomPanState = SyncedZoomPanState()

    private(set) var pageSize: PageSize
    private(set) var pageIndex = 0

    init(burst: Burst, pageSize: PageSize = .four) {
        self.burst = burst
        self.pageSize = pageSize
    }

    var pageCount: Int {
        max(1, Int(ceil(Double(burst.frameCount) / Double(pageSize.rawValue))))
    }

    var framesOnCurrentPage: [BurstFrame] {
        let start = pageIndex * pageSize.rawValue
        guard start < burst.frames.count else { return [] }
        let end = min(start + pageSize.rawValue, burst.frames.count)
        return Array(burst.frames[start..<end])
    }

    func setPageSize(_ newPageSize: PageSize) {
        guard newPageSize != pageSize else { return }
        pageSize = newPageSize
        pageIndex = 0
        zoomPanState.reset()
    }

    func goToNextPage() {
        guard pageIndex + 1 < pageCount else { return }
        pageIndex += 1
        zoomPanState.reset()
    }

    func goToPreviousPage() {
        guard pageIndex > 0 else { return }
        pageIndex -= 1
        zoomPanState.reset()
    }
}
