import SwiftUI

/// A single row in the burst list: thumbnail, capture time, frame count.
struct BurstRow: View {
    let burst: Burst
    let imageLoader: BurstImageLoading

    @State private var thumbnail: UIImage?

    private static let thumbnailSide: CGFloat = 60

    var body: some View {
        HStack(spacing: 12) {
            thumbnailView
            VStack(alignment: .leading, spacing: 4) {
                Text(burst.frames.first?.creationDate.map { Self.dateFormatter.string(from: $0) } ?? "Burst")
                    .font(.headline)
                Text("^[\(burst.frameCount) frame](inflect: true)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .task(id: burst.id) {
            await loadThumbnailIfNeeded()
        }
    }

    @ViewBuilder
    private var thumbnailView: some View {
        Group {
            if let thumbnail {
                Image(uiImage: thumbnail)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else {
                Rectangle().fill(.quaternary)
            }
        }
        .frame(width: Self.thumbnailSide, height: Self.thumbnailSide)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private func loadThumbnailIfNeeded() async {
        guard thumbnail == nil, let representativeFrame = burst.representativeFrame else { return }
        let size = CGSize(width: Self.thumbnailSide, height: Self.thumbnailSide)
        thumbnail = try? await imageLoader.loadImage(forFrameID: representativeFrame.id, targetSize: size)
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
}
