import CoreGraphics
import Observation

/// Shared zoom/pan state for one burst grid. Every cell in the grid reads
/// the same `visibleRect`; whichever cell the user is actively touching
/// updates it, and SwiftUI re-renders all the other cells to match - the
/// same fan-out the desktop app does with `viewRectChanged`/`sync_views`.
@Observable
final class SyncedZoomPanState {
    private(set) var visibleRect: NormalizedRect = .full

    /// Zooms by `factor` (>1 in, <1 out) around a gesture anchor expressed
    /// as a unit-space fraction of the cell that originated the gesture.
    func zoom(by factor: CGFloat, anchor: CGPoint) {
        visibleRect = SyncedZoomPanGeometry.zoomed(visibleRect, by: factor, anchor: anchor)
    }

    /// Pans by a drag of `translation` points measured within a cell
    /// rendered at `viewSize` points.
    func pan(translation: CGSize, viewSize: CGSize) {
        visibleRect = SyncedZoomPanGeometry.panned(visibleRect, translation: translation, viewSize: viewSize)
    }

    /// Restores the fully-zoomed-out view of the whole image.
    func reset() {
        visibleRect = .full
    }
}
