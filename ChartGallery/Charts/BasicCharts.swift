import SwiftUI
import Charts

// MARK: - Line

struct LineChartView: View {
    var body: some View {
        Chart(SampleData.revenue) { point in
            LineMark(x: .value("Month", point.label),
                     y: .value("Revenue (₹k)", point.value))
                .interpolationMethod(.catmullRom)
                .foregroundStyle(Theme.accent)
                .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
            PointMark(x: .value("Month", point.label),
                      y: .value("Revenue (₹k)", point.value))
                .foregroundStyle(Theme.accent)
                .symbolSize(36)
        }
        .chartYAxisLabel("₹k")
        .frame(height: 260)
    }
}

// MARK: - Area

struct AreaChartView: View {
    var body: some View {
        Chart(SampleData.signups) { point in
            AreaMark(x: .value("Month", point.label),
                     y: .value("Signups (k)", point.value))
                .interpolationMethod(.catmullRom)
                .foregroundStyle(LinearGradient(
                    colors: [Theme.teal.opacity(0.55), Theme.teal.opacity(0.05)],
                    startPoint: .top, endPoint: .bottom))
            LineMark(x: .value("Month", point.label),
                     y: .value("Signups (k)", point.value))
                .interpolationMethod(.catmullRom)
                .foregroundStyle(Theme.teal)
                .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
        }
        .frame(height: 260)
    }
}

// MARK: - Bar

struct BarChartView: View {
    var body: some View {
        Chart(SampleData.revenue) { point in
            BarMark(x: .value("Month", point.label),
                    y: .value("Revenue (₹k)", point.value))
                .foregroundStyle(Theme.accent.gradient)
                .cornerRadius(5)
        }
        .frame(height: 260)
    }
}

// MARK: - Horizontal bar

struct HorizontalBarChartView: View {
    var body: some View {
        Chart(SampleData.categories) { point in
            BarMark(x: .value("Users (k)", point.value),
                    y: .value("Platform", point.label))
                .foregroundStyle(Theme.orange.gradient)
                .cornerRadius(5)
                .annotation(position: .trailing) {
                    Text("\(Int(point.value))k").font(.caption).foregroundStyle(.secondary)
                }
        }
        .frame(height: 240)
    }
}

// MARK: - Grouped bar

struct GroupedBarChartView: View {
    var body: some View {
        Chart(SampleData.grouped) { point in
            BarMark(x: .value("Quarter", point.label),
                    y: .value("Sales (₹k)", point.value))
                .position(by: .value("Year", point.series))
                .foregroundStyle(by: .value("Year", point.series))
                .cornerRadius(4)
        }
        .chartForegroundStyleScale(["2025": Theme.teal, "2026": Theme.accent])
        .frame(height: 260)
    }
}

// MARK: - Stacked bar

struct StackedBarChartView: View {
    var body: some View {
        Chart(SampleData.stacked) { point in
            BarMark(x: .value("Month", point.label),
                    y: .value("Traffic (k)", point.value))
                .foregroundStyle(by: .value("Source", point.series))
                .cornerRadius(3)
        }
        .chartForegroundStyleScale(["Organic": Theme.accent, "Ads": Theme.orange, "Referral": Theme.teal])
        .frame(height: 260)
    }
}

// MARK: - Pie & Donut (SectorMark, iOS 17)

struct PieChartView: View {
    var body: some View {
        Chart(SampleData.share) { point in
            SectorMark(angle: .value("Share", point.value),
                       angularInset: 1.5)
                .cornerRadius(5)
                .foregroundStyle(by: .value("Asset", point.label))
        }
        .chartForegroundStyleScale(domain: SampleData.share.map(\.label),
                                   range: Theme.palette)
        .frame(height: 280)
    }
}

struct DonutChartView: View {
    var body: some View {
        Chart(SampleData.share) { point in
            SectorMark(angle: .value("Share", point.value),
                       innerRadius: .ratio(0.62),
                       angularInset: 1.5)
                .cornerRadius(5)
                .foregroundStyle(by: .value("Asset", point.label))
        }
        .chartForegroundStyleScale(domain: SampleData.share.map(\.label),
                                   range: Theme.palette)
        .chartBackground { _ in
            VStack(spacing: 2) {
                Text("₹8.4L").font(.title2.bold())
                Text("Portfolio").font(.caption).foregroundStyle(.secondary)
            }
        }
        .frame(height: 280)
    }
}

// MARK: - Step

struct StepChartView: View {
    private let tiers: [DataPoint] = [
        .init(label: "Jan", value: 499), .init(label: "Feb", value: 499),
        .init(label: "Mar", value: 699), .init(label: "Apr", value: 699),
        .init(label: "May", value: 699), .init(label: "Jun", value: 899),
        .init(label: "Jul", value: 899), .init(label: "Aug", value: 1199),
    ]

    var body: some View {
        Chart(tiers) { point in
            LineMark(x: .value("Month", point.label),
                     y: .value("Price (₹)", point.value))
                .interpolationMethod(.stepEnd)
                .foregroundStyle(Theme.pink)
                .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            AreaMark(x: .value("Month", point.label),
                     y: .value("Price (₹)", point.value))
                .interpolationMethod(.stepEnd)
                .foregroundStyle(Theme.pink.opacity(0.12))
        }
        .frame(height: 260)
    }
}

// MARK: - Lollipop

struct LollipopChartView: View {
    private let scores: [DataPoint] = [
        .init(label: "Swift", value: 92), .init(label: "Kotlin", value: 74),
        .init(label: "Python", value: 88), .init(label: "Go", value: 63),
        .init(label: "Rust", value: 57), .init(label: "JS", value: 81),
    ]

    var body: some View {
        Chart(scores) { point in
            BarMark(x: .value("Language", point.label),
                    y: .value("Score", point.value),
                    width: .fixed(3))
                .foregroundStyle(Theme.teal.opacity(0.5))
                .cornerRadius(2)
            PointMark(x: .value("Language", point.label),
                      y: .value("Score", point.value))
                .foregroundStyle(Theme.teal)
                .symbolSize(140)
                .annotation(position: .top) {
                    Text("\(Int(point.value))").font(.caption.bold())
                }
        }
        .chartYScale(domain: 0...105)
        .frame(height: 260)
    }
}

// MARK: - Sparkline cards

struct SparklineChartView: View {
    private let cards: [(name: String, price: String, change: Double, values: [Double])] = [
        ("NIFTY 50", "24,812", 0.84, [12, 14, 13, 16, 15, 18, 21]),
        ("SENSEX", "81,455", -0.32, [20, 19, 21, 18, 17, 18, 16]),
        ("RELIANCE", "₹2,941", 2.14, [8, 10, 9, 12, 14, 13, 17]),
        ("TCS", "₹4,120", 1.05, [10, 11, 13, 12, 14, 15, 16]),
    ]

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(cards, id: \.name) { card in
                VStack(alignment: .leading, spacing: 6) {
                    Text(card.name).font(.caption.bold()).foregroundStyle(.secondary)
                    Text(card.price).font(.headline)
                    Chart(Array(card.values.enumerated()), id: \.offset) { index, value in
                        LineMark(x: .value("t", index), y: .value("v", value))
                            .interpolationMethod(.catmullRom)
                            .foregroundStyle(card.change >= 0 ? Theme.green : Theme.red)
                            .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round))
                        AreaMark(x: .value("t", index), y: .value("v", value))
                            .interpolationMethod(.catmullRom)
                            .foregroundStyle((card.change >= 0 ? Theme.green : Theme.red).opacity(0.15))
                    }
                    .chartXAxis(.hidden).chartYAxis(.hidden)
                    .frame(height: 44)
                    Text(String(format: "%+.2f%%", card.change))
                        .font(.caption.bold())
                        .foregroundStyle(card.change >= 0 ? Theme.green : Theme.red)
                }
                .chartCard()
            }
        }
    }
}

// MARK: - Slope / dumbbell

struct SlopeChartView: View {
    private let rows: [(name: String, before: Double, after: Double)] = [
        ("Checkout conversion", 32, 47),
        ("Day-7 retention", 41, 38),
        ("Crash-free sessions", 88, 96),
        ("Avg. session (min)", 54, 71),
        ("Support CSAT", 76, 84),
    ]

    var body: some View {
        Chart {
            ForEach(rows, id: \.name) { row in
                LineMark(x: .value("When", "Before"), y: .value("Score", row.before),
                         series: .value("Metric", row.name))
                    .foregroundStyle(row.after >= row.before ? Theme.green : Theme.red)
                LineMark(x: .value("When", "After"), y: .value("Score", row.after),
                         series: .value("Metric", row.name))
                    .foregroundStyle(row.after >= row.before ? Theme.green : Theme.red)
                PointMark(x: .value("When", "Before"), y: .value("Score", row.before))
                    .foregroundStyle(.secondary)
                PointMark(x: .value("When", "After"), y: .value("Score", row.after))
                    .foregroundStyle(row.after >= row.before ? Theme.green : Theme.red)
                    .annotation(position: .trailing) {
                        Text(row.name).font(.caption2).foregroundStyle(.secondary)
                    }
            }
        }
        .chartXScale(domain: ["Before", "After"])
        .frame(height: 280)
    }
}
