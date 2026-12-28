import SwiftUI

/// A mini trading dashboard: the charts a Zerodha / Groww-style app shows.
struct TradingView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    section("Candlesticks · RELIANCE (sample)") { CandlestickChartView() }
                    section("Price + Volume") { VolumeComboChartView() }
                    section("Market Depth") { DepthChartView() }
                    section("Watchlist Sparklines") { SparklineChartView() }
                    section("Portfolio Allocation") { DonutChartView() }
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Trading")
        }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text("NIFTY 50").font(.caption.bold()).foregroundStyle(.secondary)
                Text("24,812.45").font(.largeTitle.bold())
            }
            Spacer()
            Label("+0.84%", systemImage: "arrow.up.right")
                .font(.headline)
                .foregroundStyle(Theme.green)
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
