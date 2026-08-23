import SwiftUI

/// Renders one burst frame, cropped/scaled to `zoomPanState.visibleRect`.
/// Pinch and drag gestures update the *shared* `zoomPanState`, which is
/// what makes every other cell in the grid track along - the same fan-out
/// the desktop app gets from `viewRectChanged`/`sync_views`.
struct ZoomableGridCell: View {
    let frame: BurstFrame
    let imageLoader: BurstImageLoading
    let zoomPanState: SyncedZoomPanState

    @State private var image: UIImage?
    // Gesture values report the *cumulative* change since the gesture
    // began, not a per-update delta, so we track the last reported value
    // to derive the incremental change to feed into zoomPanState.
    @State private var lastMagnification: CGFloat = 1
    @State private var lastDragTranslation: CGSize = .zero

    var body: some View {
        GeometryReader { proxy in
            let viewSize = proxy.size
            cellContent(viewSize: viewSize)
                .frame(width: viewSize.width, height: viewSize.height)
                .clipped()
                .contentShape(Rectangle())
                .gesture(magnifyGesture)
                .simultaneousGesture(dragGesture(viewSize: viewSize))
                .task(id: frame.id) {
                    await loadImage(targetSize: viewSize)
                }
        }
    }

    @ViewBuilder
    private func cellContent(viewSize: CGSize) -> some View {
        if let image {
            let rect = zoomPanState.visibleRect
            Image(uiImage: image)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: viewSize.width, height: viewSize.height)
                .offset(x: -rect.x * viewSize.width, y: -rect.y * viewSize.height)
                .scaleEffect(1 / rect.width, anchor: .topLeading)
        } else {
            ProgressView()
        }
    }

    private var magnifyGesture: some Gesture {
        MagnifyGesture()
            .onChanged { value in
                let incrementalFactor = value.magnification / lastMagnification
                lastMagnification = value.magnification
                zoomPanState.zoom(
                    by: incrementalFactor,
                    anchor: CGPoint(x: value.startAnchor.x, y: value.startAnchor.y)
                )
            }
            .onEnded { _ in
                lastMagnification = 1
            }
    }

    private func dragGesture(viewSize: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 2)
            .onChanged { value in
                let delta = CGSize(
                    width: value.translation.width - lastDragTranslation.width,
                    height: value.translation.height - lastDragTranslation.height
                )
                lastDragTranslation = value.translation
                zoomPanState.pan(translation: delta, viewSize: viewSize)
            }
            .onEnded { _ in
                lastDragTranslation = .zero
            }
    }

    private func loadImage(targetSize: CGSize) async {
        image = try? await imageLoader.loadImage(forFrameID: frame.id, targetSize: targetSize)
    }
}
