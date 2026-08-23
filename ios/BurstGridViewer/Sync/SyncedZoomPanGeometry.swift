import CoreGraphics

/// Pure geometry for the synchronized zoom/pan grid. No PhotoKit, UIKit, or
/// SwiftUI dependency, so it can be reasoned about (and unit tested) in
/// isolation from gesture recognizers and the Photos library.
enum SyncedZoomPanGeometry {
    /// The maximum allowed zoom: at this level the visible rect covers
    /// `1 / maxScale` of the image along each axis.
    static let maxScale: CGFloat = 8

    /// Returns `rect` zoomed by `factor` (>1 zooms in, <1 zooms out),
    /// keeping the point at `anchor` fixed on screen.
    ///
    /// - Parameter anchor: The pinch/gesture focal point, expressed as a
    ///   unit-space fraction of the *view* (`(0, 0)` top-left, `(1, 1)`
    ///   bottom-right of the rendered cell) - not of the full image.
    static func zoomed(_ rect: NormalizedRect, by factor: CGFloat, anchor: CGPoint) -> NormalizedRect {
        guard factor.isFinite, factor > 0 else { return rect }

        let minSize: CGFloat = 1 / maxScale
        let newWidth = (rect.width / factor).clamped(to: minSize...1)
        let newHeight = (rect.height / factor).clamped(to: minSize...1)

        // The image-space point currently under the anchor must stay under
        // the anchor after resizing, so solve for the new origin from it.
        let anchorInImageSpace = CGPoint(
            x: rect.x + anchor.x * rect.width,
            y: rect.y + anchor.y * rect.height
        )
        let newX = (anchorInImageSpace.x - anchor.x * newWidth).clamped(to: 0...(1 - newWidth))
        let newY = (anchorInImageSpace.y - anchor.y * newHeight).clamped(to: 0...(1 - newHeight))

        return NormalizedRect(x: newX, y: newY, width: newWidth, height: newHeight)
    }

    /// Returns `rect` panned by a drag of `translation` points measured
    /// within a cell rendered at `viewSize` points. Panning never changes
    /// the zoom level (width/height of `rect`).
    static func panned(_ rect: NormalizedRect, translation: CGSize, viewSize: CGSize) -> NormalizedRect {
        guard viewSize.width > 0, viewSize.height > 0 else { return rect }

        // Dragging the content right/down should reveal image content that
        // was to the left/above, i.e. the visible rect's origin moves the
        // opposite way of the finger.
        let dx = -(translation.width / viewSize.width) * rect.width
        let dy = -(translation.height / viewSize.height) * rect.height

        let newX = (rect.x + dx).clamped(to: 0...(1 - rect.width))
        let newY = (rect.y + dy).clamped(to: 0...(1 - rect.height))

        return NormalizedRect(x: newX, y: newY, width: rect.width, height: rect.height)
    }
}

private extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
