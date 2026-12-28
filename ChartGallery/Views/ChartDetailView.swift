import SwiftUI

struct ChartDetailView: View {
    let info: ChartInfo

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                chart
                    .chartCard()

                infoCard(title: "Best for", symbol: "target", text: info.bestFor)
                infoCard(title: "Used in", symbol: "app.badge", text: info.usedIn)
                infoCard(title: "How to read it", symbol: "eye", text: info.howToRead)
                infoCard(title: "Built with", symbol: "hammer", text: info.implementation)
            }
            .padding(16)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(info.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder private var chart: some View {
        switch info.kind {
        case .line: LineChartView()
        case .area: AreaChartView()
        case .bar: BarChartView()
        case .horizontalBar: HorizontalBarChartView()
        case .groupedBar: GroupedBarChartView()
        case .stackedBar: StackedBarChartView()
        case .pie: PieChartView()
        case .donut: DonutChartView()
        case .step: StepChartView()
        case .lollipop: LollipopChartView()
        case .sparkline: SparklineChartView()
        case .slope: SlopeChartView()
        case .candlestick: CandlestickChartView()
        case .ohlc: OHLCChartView()
        case .volumeCombo: VolumeComboChartView()
        case .depth: DepthChartView()
        case .scatter: ScatterChartView()
        case .bubble: BubbleChartView()
        case .histogram: HistogramChartView()
        case .boxPlot: BoxPlotChartView()
        case .heatmap: HeatmapChartView()
        case .radar: RadarChartView()
        case .treemap: TreemapChartView()
        case .waffle: WaffleChartView()
        case .funnel: FunnelChartView()
        case .waterfall: WaterfallChartView()
        case .gauge: GaugeChartView()
        case .rings: RingsChartView()
        case .sankey: SankeyChartView()
        case .range: RangeChartView()
        }
    }

    private func infoCard(title: String, symbol: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: symbol)
                .font(.subheadline.bold())
                .foregroundStyle(Theme.accent)
            Text(text).font(.subheadline)
        }
        .chartCard()
    }
}
