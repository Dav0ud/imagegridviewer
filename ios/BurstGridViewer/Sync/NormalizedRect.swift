import CoreGraphics

/// A rectangle expressed in normalized image coordinates: `(0, 0)` is the
/// top-left corner of the full image and `(1, 1)` is the bottom-right
/// corner, regardless of the image's actual pixel dimensions.
///
/// Burst frames share (near enough) the same framing, so a single
/// `NormalizedRect` denoting "the portion of the image currently visible"
/// can drive every grid cell at once, the same way the desktop app
/// broadcasts one `QRectF` to every `ZoomableView` via `setViewRect`.
struct NormalizedRect: Equatable {
    var x: CGFloat
    var y: CGFloat
    var width: CGFloat
    var height: CGFloat

    /// The entire image, fully zoomed out.
    static let full = NormalizedRect(x: 0, y: 0, width: 1, height: 1)

    var maxX: CGFloat { x + width }
    var maxY: CGFloat { y + height }

    var center: CGPoint {
        CGPoint(x: x + width / 2, y: y + height / 2)
    }
}
