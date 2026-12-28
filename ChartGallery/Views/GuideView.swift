import SwiftUI

/// "Which chart should I use?" — decision guide grouped by the question
/// the user is trying to answer.
struct GuideView: View {
    private struct Question: Identifiable {
        let id = UUID()
        let question: String
        let symbol: String
        let answer: String
        let kinds: [ChartKind]
    }

    private let questions: [Question] = [
        .init(question: "How is it changing over time?", symbol: "clock.arrow.circlepath",
              answer: "Line for direction, area for volume, step for values that jump at a moment, sparkline for a glance inside a card.",
              kinds: [.line, .area, .step, .sparkline]),
        .init(question: "Which category is biggest?", symbol: "list.number",
              answer: "Bar chart. Horizontal bars when labels are long; grouped bars to compare sub-groups; lollipop for a lighter ranking.",
              kinds: [.bar, .horizontalBar, .groupedBar, .lollipop]),
        .init(question: "What share does each part hold?", symbol: "chart.pie.fill",
              answer: "Donut for a few parts with a headline total, stacked bar across categories, treemap for hierarchy, waffle when people should count the percent.",
              kinds: [.donut, .pie, .stackedBar, .treemap, .waffle]),
        .init(question: "What did the market do?", symbol: "chart.line.uptrend.xyaxis",
              answer: "Candlesticks (or OHLC) for open/high/low/close, volume combo to confirm moves, depth chart for the order book.",
              kinds: [.candlestick, .ohlc, .volumeCombo, .depth]),
        .init(question: "Are these two things related?", symbol: "link",
              answer: "Scatter plot. Add bubble size for a third variable; heatmap when both axes are categories.",
              kinds: [.scatter, .bubble, .heatmap]),
        .init(question: "How is the data spread out?", symbol: "chart.bar.xaxis",
              answer: "Histogram for the shape of one variable; box plot to compare spread, median and outliers across groups.",
              kinds: [.histogram, .boxPlot]),
        .init(question: "Where do users drop off / money flow?", symbol: "arrow.triangle.branch",
              answer: "Funnel for stage conversion, Sankey for flows between stages, waterfall for how a total is built step by step.",
              kinds: [.funnel, .sankey, .waterfall]),
        .init(question: "Are we hitting the target?", symbol: "target",
              answer: "Gauge for one KPI in zones, rings for goal completion, range bars when the forecast has uncertainty.",
              kinds: [.gauge, .rings, .range]),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(questions) { item in
                        VStack(alignment: .leading, spacing: 8) {
                            Label(item.question, systemImage: item.symbol)
                                .font(.headline)
                            Text(item.answer)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(item.kinds, id: \.self) { kind in
                                        if let info = Catalogue.all.first(where: { $0.kind == kind }) {
                                            NavigationLink(value: info) {
                                                Label(info.title, systemImage: info.symbol)
                                                    .font(.caption.bold())
                                                    .padding(.horizontal, 10)
                                                    .padding(.vertical, 6)
                                                    .background(Theme.accent.opacity(0.12), in: Capsule())
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        .chartCard()
                    }
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Which Chart?")
            .navigationDestination(for: ChartInfo.self) { info in
                ChartDetailView(info: info)
            }
        }
    }
}
