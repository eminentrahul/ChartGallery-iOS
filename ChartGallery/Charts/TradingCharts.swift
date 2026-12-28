import SwiftUI
import Charts

// MARK: - Candlestick (custom Canvas — Swift Charts has no candle mark)

struct CandlestickChartView: View {
    @State private var selected: Candle?

    private var candles: [Candle] { SampleData.candles }
    private var minPrice: Double { candles.map(\.low).min() ?? 0 }
    private var maxPrice: Double { candles.map(\.high).max() ?? 1 }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            readout
            Canvas { context, size in
                let pad: CGFloat = 8
                let plotW = size.width - pad * 2
                let plotH = size.height - pad * 2
                let step = plotW / CGFloat(candles.count)
                let bodyW = max(4, step * 0.62)

                func y(_ price: Double) -> CGFloat {
                    pad + plotH * CGFloat(1 - (price - minPrice) / (maxPrice - minPrice))
                }

                // Gridlines
                for i in 0...4 {
                    let gy = pad + plotH * CGFloat(i) / 4
                    var line = Path()
                    line.move(to: CGPoint(x: pad, y: gy))
                    line.addLine(to: CGPoint(x: size.width - pad, y: gy))
                    context.stroke(line, with: .color(.secondary.opacity(0.18)), lineWidth: 1)
                }

                for (index, candle) in candles.enumerated() {
                    let cx = pad + step * (CGFloat(index) + 0.5)
                    let color = candle.isUp ? Theme.green : Theme.red

                    // Wick
                    var wick = Path()
                    wick.move(to: CGPoint(x: cx, y: y(candle.high)))
                    wick.addLine(to: CGPoint(x: cx, y: y(candle.low)))
                    context.stroke(wick, with: .color(color), lineWidth: 1.4)

                    // Body
                    let top = y(max(candle.open, candle.close))
                    let bottom = y(min(candle.open, candle.close))
                    let rect = CGRect(x: cx - bodyW / 2, y: top,
                                      width: bodyW, height: max(2, bottom - top))
                    context.fill(Path(roundedRect: rect, cornerRadius: 1.5), with: .color(color))

                    if selected?.id == candle.id {
                        var cross = Path()
                        cross.move(to: CGPoint(x: cx, y: pad))
                        cross.addLine(to: CGPoint(x: cx, y: size.height - pad))
                        context.stroke(cross, with: .color(.secondary.opacity(0.6)),
                                       style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    }
                }
            }
            .frame(height: 280)
            .contentShape(Rectangle())
            .overlay {
                GeometryReader { geo in
                    Color.clear
                        .contentShape(Rectangle())
                        .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                            let step = geo.size.width / CGFloat(candles.count)
                            let index = min(candles.count - 1,
                                            max(0, Int(value.location.x / step)))
                            selected = candles[index]
                        })
                }
            }
            Text("Drag across the chart to inspect a candle.")
                .font(.caption).foregroundStyle(.secondary)
        }
    }

    @ViewBuilder private var readout: some View {
        let candle = selected ?? candles.last
        if let candle {
            HStack(spacing: 14) {
                Label("Day \(candle.day)", systemImage: "calendar")
                Text("O \(Int(candle.open))")
                Text("H \(Int(candle.high))")
                Text("L \(Int(candle.low))")
                Text("C \(Int(candle.close))")
                    .foregroundStyle(candle.isUp ? Theme.green : Theme.red)
                    .bold()
            }
            .font(.caption.monospacedDigit())
            .foregroundStyle(.secondary)
        }
    }
}

// MARK: - OHLC bars

struct OHLCChartView: View {
    private var candles: [Candle] { Array(SampleData.candles.prefix(20)) }
    private var minPrice: Double { candles.map(\.low).min() ?? 0 }
    private var maxPrice: Double { candles.map(\.high).max() ?? 1 }

    var body: some View {
        Canvas { context, size in
            let pad: CGFloat = 10
            let plotW = size.width - pad * 2
            let plotH = size.height - pad * 2
            let step = plotW / CGFloat(candles.count)
            let tick = step * 0.32

            func y(_ price: Double) -> CGFloat {
                pad + plotH * CGFloat(1 - (price - minPrice) / (maxPrice - minPrice))
            }

            for (index, candle) in candles.enumerated() {
                let cx = pad + step * (CGFloat(index) + 0.5)
                let color = candle.isUp ? Theme.green : Theme.red
                var path = Path()
                path.move(to: CGPoint(x: cx, y: y(candle.high)))          // high → low
                path.addLine(to: CGPoint(x: cx, y: y(candle.low)))
                path.move(to: CGPoint(x: cx - tick, y: y(candle.open)))   // open tick (left)
                path.addLine(to: CGPoint(x: cx, y: y(candle.open)))
                path.move(to: CGPoint(x: cx, y: y(candle.close)))         // close tick (right)
                path.addLine(to: CGPoint(x: cx + tick, y: y(candle.close)))
                context.stroke(path, with: .color(color),
                               style: StrokeStyle(lineWidth: 2, lineCap: .round))
            }
        }
        .frame(height: 260)
    }
}

// MARK: - Price + volume combo

struct VolumeComboChartView: View {
    var body: some View {
        VStack(spacing: 0) {
            Chart(SampleData.candles) { candle in
                LineMark(x: .value("Day", candle.day),
                         y: .value("Close (₹)", candle.close))
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(Theme.accent)
                    .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
                AreaMark(x: .value("Day", candle.day),
                         y: .value("Close (₹)", candle.close))
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(LinearGradient(
                        colors: [Theme.accent.opacity(0.35), Theme.accent.opacity(0.02)],
                        startPoint: .top, endPoint: .bottom))
            }
            .chartYScale(domain: .automatic(includesZero: false))
            .chartXAxis(.hidden)
            .frame(height: 190)

            Chart(SampleData.candles) { candle in
                BarMark(x: .value("Day", candle.day),
                        y: .value("Volume", candle.volume))
                    .foregroundStyle((candle.isUp ? Theme.green : Theme.red).opacity(0.65))
                    .cornerRadius(2)
            }
            .chartYAxis(.hidden)
            .frame(height: 90)
        }
    }
}

// MARK: - Market depth (cumulative order book)

struct DepthChartView: View {
    private struct Level: Identifiable {
        let id = UUID()
        let price: Double
        let cumulative: Double
        let side: String
    }

    private var levels: [Level] {
        var result: [Level] = []
        var bidTotal = 0.0
        for i in stride(from: 10, through: 1, by: -1) {          // bids below ₹1,000
            bidTotal += Double(i * i) * 1.7
            result.append(Level(price: 1000 - Double(i) * 4, cumulative: bidTotal, side: "Bids"))
        }
        var askTotal = 0.0
        for i in 1...10 {                                          // asks above ₹1,000
            askTotal += Double(i * i) * 1.35
            result.append(Level(price: 1000 + Double(i) * 4, cumulative: askTotal, side: "Asks"))
        }
        return result
    }

    var body: some View {
        Chart(levels) { level in
            AreaMark(x: .value("Price (₹)", level.price),
                     y: .value("Cumulative qty", level.cumulative))
                .interpolationMethod(.stepEnd)
                .foregroundStyle(by: .value("Side", level.side))
                .opacity(0.35)
            LineMark(x: .value("Price (₹)", level.price),
                     y: .value("Cumulative qty", level.cumulative),
                     series: .value("Side", level.side))
                .interpolationMethod(.stepEnd)
                .foregroundStyle(by: .value("Side", level.side))
            RuleMark(x: .value("Last price", 1000.0))
                .foregroundStyle(.secondary)
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                .annotation(position: .top) {
                    Text("₹1,000").font(.caption.bold()).foregroundStyle(.secondary)
                }
        }
        .chartForegroundStyleScale(["Bids": Theme.green, "Asks": Theme.red])
        .frame(height: 260)
    }
}
