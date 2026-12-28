import SwiftUI

/// The analyst's toolkit on one scrollable dashboard.
struct DataScienceView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Distribution, correlation, density and spread — the charts behind every data-science notebook, rebuilt natively in SwiftUI.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    section("Scatter · correlation") { ScatterChartView() }
                    section("Histogram · distribution") { HistogramChartView() }
                    section("Box Plot · spread & outliers") { BoxPlotChartView() }
                    section("Heatmap · intensity") { HeatmapChartView() }
                    section("Bubble · 3 variables") { BubbleChartView() }
                    section("Radar · profile comparison") { RadarChartView() }
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Data Science")
        }
    }

    private func section<Content: View>(_ title: String,
                                        @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.headline)
            content().chartCard()
        }
    }
}
