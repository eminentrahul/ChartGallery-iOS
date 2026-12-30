import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            GalleryView()
                .tabItem { Label("Gallery", systemImage: "square.grid.2x2.fill") }

            TradingView()
                .tabItem { Label("Trading", systemImage: "chart.line.uptrend.xyaxis") }

            DataScienceView()
                .tabItem { Label("Data Science", systemImage: "function") }

            PlaygroundView()
                .tabItem { Label("Playground", systemImage: "slider.horizontal.3") }

            GuideView()
                .tabItem { Label("Guide", systemImage: "questionmark.circle.fill") }
        }
        .tint(Theme.accent)
    }
}

#Preview {
    ContentView()
}
