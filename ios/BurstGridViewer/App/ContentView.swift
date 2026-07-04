import SwiftUI

/// Temporary placeholder root view. Replaced by the burst browser once the
/// Photos integration lands (see project TODOs in ios/README.md).
struct ContentView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "square.grid.2x2")
                .font(.system(size: 48))
                .foregroundStyle(.tint)
            Text("Burst Grid Viewer")
                .font(.title2)
                .bold()
            Text("Coming soon: browse your camera's burst sequences.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
    }
}

#Preview {
    ContentView()
}
