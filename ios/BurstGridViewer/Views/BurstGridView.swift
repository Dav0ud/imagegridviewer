import SwiftUI

/// Shows a page of a burst's frames at once, all zooming and panning in
/// sync, so you can zoom into one face and compare it across every frame
/// simultaneously.
struct BurstGridView: View {
    @State private var viewModel: BurstGridViewModel
    private let imageLoader: BurstImageLoading

    init(burst: Burst, imageLoader: BurstImageLoading) {
        _viewModel = State(wrappedValue: BurstGridViewModel(burst: burst))
        self.imageLoader = imageLoader
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                LazyVGrid(columns: gridColumns, spacing: 2) {
                    ForEach(viewModel.framesOnCurrentPage) { frame in
                        ZoomableGridCell(frame: frame, imageLoader: imageLoader, zoomPanState: viewModel.zoomPanState)
                            .aspectRatio(frame.pixelSize, contentMode: .fit)
                    }
                }
                .padding(2)
            }
            controls
        }
        .navigationTitle("Burst")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var gridColumns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 2), count: viewModel.pageSize.columns)
    }

    private var controls: some View {
        VStack(spacing: 8) {
            if viewModel.pageCount > 1 {
                HStack {
                    Button("Previous", systemImage: "chevron.left") {
                        viewModel.goToPreviousPage()
                    }
                    .disabled(viewModel.pageIndex == 0)

                    Spacer()

                    Text("Page \(viewModel.pageIndex + 1) of \(viewModel.pageCount)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)

                    Spacer()

                    Button("Next", systemImage: "chevron.right") {
                        viewModel.goToNextPage()
                    }
                    .disabled(viewModel.pageIndex == viewModel.pageCount - 1)
                }
                .labelStyle(.iconOnly)
            }

            Picker("Frames per page", selection: pageSizeBinding) {
                ForEach(BurstGridViewModel.PageSize.allCases) { size in
                    Text(size.label).tag(size)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding()
    }

    private var pageSizeBinding: Binding<BurstGridViewModel.PageSize> {
        Binding(
            get: { viewModel.pageSize },
            set: { viewModel.setPageSize($0) }
        )
    }
}

#Preview {
    NavigationStack {
        BurstGridView(
            burst: Burst(
                id: "1",
                frames: (0..<10).map {
                    BurstFrame(
                        id: "frame-\($0)",
                        creationDate: .now,
                        pixelSize: CGSize(width: 4032, height: 3024),
                        isFavorite: $0 == 3
                    )
                }
            ),
            imageLoader: FakeImageLoader()
        )
    }
}
