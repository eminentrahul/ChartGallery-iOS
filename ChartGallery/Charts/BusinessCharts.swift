import SwiftUI
import Charts

// MARK: - Funnel

struct FunnelChartView: View {
    private let stages: [(name: String, users: Double)] = [
        ("Visited app store", 100_000),
        ("Installed", 62_000),
        ("Signed up", 41_000),
        ("First purchase", 18_500),
        ("Subscribed", 7_200),
    ]

    var body: some View {
        VStack(spacing: 6) {
            ForEach(Array(stages.enumerated()), id: \.offset) { index, stage in
                let fraction = stage.users / (stages.first?.users ?? 1)
                HStack {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Theme.palette[index % Theme.palette.count].opacity(0.9))
                        HStack {
                            Text(stage.name).font(.subheadline.bold()).foregroundStyle(.white)
                            Spacer()
                            Text(stage.users.formatted(.number.notation(.compactName)))
                                .font(.subheadline.bold()).foregroundStyle(.white)
                            Text("\(Int(fraction * 100))%")
                                .font(.caption).foregroundStyle(.white.opacity(0.85))
                        }
                        .padding(.horizontal, 14)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 46)
                    .padding(.horizontal, CGFloat(1 - fraction) * 70)
                }
                if index < stages.count - 1 {
                    let drop = 1 - stages[index + 1].users / stage.users
                    Text("▼ \(Int(drop * 100))% drop")
                        .font(.caption2.bold()).foregroundStyle(Theme.red)
                }
            }
        }
    }
}

// MARK: - Waterfall

struct WaterfallChartView: View {
    private struct Step: Identifiable {
        let id = UUID()
        let label: String
        let start: Double
        let end: Double
        let isTotal: Bool
    }

    private let steps: [Step] = [
        .init(label: "Revenue", start: 0, end: 120, isTotal: true),
        .init(label: "COGS", start: 120, end: 82, isTotal: false),
        .init(label: "Salaries", start: 82, end: 54, isTotal: false),
        .init(label: "Marketing", start: 54, end: 38, isTotal: false),
        .init(label: "Other income", start: 38, end: 47, isTotal: false),
        .init(label: "Profit", start: 0, end: 47, isTotal: true),
    ]

    var body: some View {
        Chart(steps) { step in
            BarMark(x: .value("Step", step.label),
                    yStart: .value("From", min(step.start, step.end)),
                    yEnd: .value("To", max(step.start, step.end)))
                .foregroundStyle(step.isTotal ? Theme.accent
                                 : (step.end >= step.start ? Theme.green : Theme.red))
                .cornerRadius(4)
                .annotation(position: .top) {
                    Text("\(Int(step.end))").font(.caption2.bold()).foregroundStyle(.secondary)
                }
        }
        .chartYAxisLabel("₹ lakh")
        .frame(height: 270)
    }
}

// MARK: - Gauge

struct GaugeChartView: View {
    @State private var score: Double = 76

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                // Coloured zones: red 0–40, amber 40–70, green 70–100.
                // Circle centre sits low in the frame so only the top arc shows.
                arc(from: 0.00, to: 0.40, color: Theme.red)
                arc(from: 0.40, to: 0.70, color: Theme.orange)
                arc(from: 0.70, to: 1.00, color: Theme.green)
                // Needle, pivoting around the same centre
                Capsule()
                    .fill(Color.primary)
                    .frame(width: 4, height: 92)
                    .offset(y: -46)
                    .rotationEffect(.degrees(-90 + score / 100 * 180))
                    .offset(y: 62)
                Circle().fill(Color.primary).frame(width: 14, height: 14)
                    .offset(y: 62)
            }
            .frame(height: 185)
            VStack(spacing: 0) {
                Text("\(Int(score))").font(.largeTitle.bold())
                Text("Credit health").font(.caption).foregroundStyle(.secondary)
            }
            Slider(value: $score, in: 0...100) {
                Text("Score")
            }
            .tint(Theme.accent)
            Text("Drag the slider — the needle follows.")
                .font(.caption).foregroundStyle(.secondary)
        }
    }

    private func arc(from: Double, to: Double, color: Color) -> some View {
        Circle()
            .trim(from: CGFloat(0.5 + from / 2), to: CGFloat(0.5 + to / 2))
            .stroke(color, style: StrokeStyle(lineWidth: 26, lineCap: .butt))
            .frame(width: 250, height: 250)
            .offset(y: 62) // same centre as the needle pivot
    }
}

// MARK: - Progress rings

struct RingsChartView: View {
    private let rings: [(name: String, progress: Double, color: Color, detail: String)] = [
        ("Move", 0.82, Theme.red, "656 / 800 kcal"),
        ("Exercise", 0.63, Theme.green, "19 / 30 min"),
        ("Stand", 1.0, Theme.teal, "12 / 12 hrs"),
    ]

    var body: some View {
        HStack(spacing: 28) {
            ZStack {
                ForEach(Array(rings.enumerated()), id: \.offset) { index, ring in
                    let diameter = 210 - CGFloat(index) * 52
                    Circle()
                        .stroke(ring.color.opacity(0.18), lineWidth: 20)
                        .frame(width: diameter, height: diameter)
                    Circle()
                        .trim(from: 0, to: CGFloat(min(ring.progress, 1)))
                        .stroke(ring.color, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                        .frame(width: diameter, height: diameter)
                        .rotationEffect(.degrees(-90))
                }
            }
            VStack(alignment: .leading, spacing: 16) {
                ForEach(rings, id: \.name) { ring in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(ring.name).font(.headline).foregroundStyle(ring.color)
                        Text(ring.detail).font(.subheadline).foregroundStyle(.secondary)
                        Text("\(Int(ring.progress * 100))%").font(.caption.bold())
                    }
                }
            }
            Spacer()
        }
        .frame(height: 240)
    }
}

// MARK: - Sankey / flow (simplified bezier bands)

struct SankeyChartView: View {
    private struct Flow { let from: Int; let to: Int; let amount: Double }
    private let sources = ["Salary", "Freelance", "Investments"]
    private let sinks = ["Rent", "Food", "Travel", "Savings"]
    private let flows: [Flow] = [
        .init(from: 0, to: 0, amount: 30), .init(from: 0, to: 1, amount: 18),
        .init(from: 0, to: 3, amount: 22), .init(from: 1, to: 2, amount: 14),
        .init(from: 1, to: 3, amount: 10), .init(from: 2, to: 3, amount: 16),
        .init(from: 2, to: 1, amount: 6),
    ]

    var body: some View {
        Canvas { context, size in
            let barW: CGFloat = 16
            let leftX: CGFloat = 92
            let rightX = size.width - 92 - barW
            let total = flows.reduce(0) { $0 + $1.amount }
            let usableH = size.height - 30

            func nodeY(index: Int, count: Int, totals: [Double]) -> (y: CGFloat, height: CGFloat) {
                let gap: CGFloat = 14
                let scale = (usableH - gap * CGFloat(count - 1)) / CGFloat(total)
                var y: CGFloat = 15
                for i in 0..<index { y += CGFloat(totals[i]) * scale + gap }
                return (y, CGFloat(totals[index]) * scale)
            }

            let sourceTotals = sources.indices.map { i in flows.filter { $0.from == i }.reduce(0) { $0 + $1.amount } }
            let sinkTotals = sinks.indices.map { i in flows.filter { $0.to == i }.reduce(0) { $0 + $1.amount } }
            let scale = (usableH - 14 * 3) / CGFloat(total)

            // Bands first (under the node bars)
            var sourceCursor = sources.indices.map { nodeY(index: $0, count: sources.count, totals: sourceTotals).y }
            var sinkCursor = sinks.indices.map { nodeY(index: $0, count: sinks.count, totals: sinkTotals).y }
            for flow in flows {
                let h = CGFloat(flow.amount) * scale
                let y1 = sourceCursor[flow.from]; sourceCursor[flow.from] += h
                let y2 = sinkCursor[flow.to]; sinkCursor[flow.to] += h
                let x1 = leftX + barW, x2 = rightX
                let midX = (x1 + x2) / 2
                var band = Path()
                band.move(to: CGPoint(x: x1, y: y1))
                band.addCurve(to: CGPoint(x: x2, y: y2),
                              control1: CGPoint(x: midX, y: y1), control2: CGPoint(x: midX, y: y2))
                band.addLine(to: CGPoint(x: x2, y: y2 + h))
                band.addCurve(to: CGPoint(x: x1, y: y1 + h),
                              control1: CGPoint(x: midX, y: y2 + h), control2: CGPoint(x: midX, y: y1 + h))
                band.closeSubpath()
                context.fill(band, with: .color(
                    Theme.palette[flow.from % Theme.palette.count].opacity(0.38)))
            }

            // Node bars + labels
            for (index, name) in sources.enumerated() {
                let node = nodeY(index: index, count: sources.count, totals: sourceTotals)
                let rect = CGRect(x: leftX, y: node.y, width: barW, height: node.height)
                context.fill(Path(roundedRect: rect, cornerRadius: 4),
                             with: .color(Theme.palette[index % Theme.palette.count]))
                context.draw(Text(name).font(.caption.bold()),
                             at: CGPoint(x: leftX - 8, y: node.y + node.height / 2),
                             anchor: .trailing)
            }
            for (index, name) in sinks.enumerated() {
                let node = nodeY(index: index, count: sinks.count, totals: sinkTotals)
                let rect = CGRect(x: rightX, y: node.y, width: barW, height: node.height)
                context.fill(Path(roundedRect: rect, cornerRadius: 4),
                             with: .color(Theme.palette[(index + 3) % Theme.palette.count]))
                context.draw(Text(name).font(.caption.bold()),
                             at: CGPoint(x: rightX + barW + 8, y: node.y + node.height / 2),
                             anchor: .leading)
            }
        }
        .frame(height: 290)
    }
}

// MARK: - Range / error bars

struct RangeChartView: View {
    private struct Forecast: Identifiable {
        let id = UUID()
        let day: String
        let low: Double
        let high: Double
        let expected: Double
    }
    private let forecasts: [Forecast] = [
        .init(day: "Mon", low: 24, high: 33, expected: 29),
        .init(day: "Tue", low: 25, high: 34, expected: 30),
        .init(day: "Wed", low: 23, high: 31, expected: 27),
        .init(day: "Thu", low: 22, high: 29, expected: 26),
        .init(day: "Fri", low: 24, high: 32, expected: 28),
        .init(day: "Sat", low: 26, high: 35, expected: 31),
        .init(day: "Sun", low: 27, high: 36, expected: 32),
    ]

    var body: some View {
        Chart(forecasts) { forecast in
            BarMark(x: .value("Day", forecast.day),
                    yStart: .value("Low °C", forecast.low),
                    yEnd: .value("High °C", forecast.high),
                    width: .fixed(16))
                .foregroundStyle(LinearGradient(colors: [Theme.orange, Theme.teal],
                                                startPoint: .top, endPoint: .bottom))
                .cornerRadius(8)
            PointMark(x: .value("Day", forecast.day),
                      y: .value("Expected °C", forecast.expected))
                .foregroundStyle(.white)
                .symbolSize(70)
        }
        .chartYScale(domain: 15...42)
        .chartYAxisLabel("°C")
        .frame(height: 270)
    }
}
