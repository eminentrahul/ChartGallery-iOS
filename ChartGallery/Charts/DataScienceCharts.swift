import SwiftUI
import Charts
import Foundation

// MARK: - Scatter

struct ScatterChartView: View {
    var body: some View {
        Chart {
            ForEach(Array(SampleData.scatter.enumerated()), id: \.offset) { _, point in
                PointMark(x: .value("Study hours", point.x),
                          y: .value("Score", point.y))
                    .foregroundStyle(Theme.accent.opacity(0.75))
                    .symbolSize(55)
            }
            // Trend line (least-squares look, hard-coded for the sample)
            LineMark(x: .value("Study hours", 0.0), y: .value("Score", 3.0))
                .foregroundStyle(Theme.orange)
                .lineStyle(StrokeStyle(lineWidth: 2, dash: [6, 4]))
            LineMark(x: .value("Study hours", 10.0), y: .value("Score", 19.0))
                .foregroundStyle(Theme.orange)
                .lineStyle(StrokeStyle(lineWidth: 2, dash: [6, 4]))
        }
        .chartXAxisLabel("Study hours / day")
        .chartYAxisLabel("Score")
        .frame(height: 270)
    }
}

// MARK: - Bubble (custom Canvas: x, y and area = 3 variables)

struct BubbleChartView: View {
    private struct Bubble { let name: String; let x: Double; let y: Double; let size: Double }
    private let bubbles: [Bubble] = [
        .init(name: "India", x: 2.6, y: 71, size: 1420),
        .init(name: "USA", x: 76, y: 79, size: 335),
        .init(name: "China", x: 12.5, y: 78, size: 1410),
        .init(name: "Japan", x: 34, y: 84, size: 124),
        .init(name: "Brazil", x: 8.9, y: 76, size: 216),
        .init(name: "Nigeria", x: 2.2, y: 53, size: 223),
        .init(name: "Germany", x: 51, y: 81, size: 84),
        .init(name: "Indonesia", x: 4.8, y: 72, size: 277),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Canvas { context, size in
                let pad: CGFloat = 26
                let plotW = size.width - pad * 2
                let plotH = size.height - pad * 2
                func px(_ x: Double) -> CGFloat { pad + plotW * CGFloat(log10(x + 1) / log10(85)) }
                func py(_ y: Double) -> CGFloat { pad + plotH * CGFloat(1 - (y - 45) / 45) }

                for (index, bubble) in bubbles.enumerated() {
                    let radius = CGFloat(sqrt(bubble.size)) * 0.85
                    let rect = CGRect(x: px(bubble.x) - radius, y: py(bubble.y) - radius,
                                      width: radius * 2, height: radius * 2)
                    let color = Theme.palette[index % Theme.palette.count]
                    context.fill(Path(ellipseIn: rect), with: .color(color.opacity(0.45)))
                    context.stroke(Path(ellipseIn: rect), with: .color(color), lineWidth: 1.5)
                    context.draw(Text(bubble.name).font(.caption2.bold()),
                                 at: CGPoint(x: px(bubble.x), y: py(bubble.y)))
                }
            }
            .frame(height: 270)
            Text("x = GDP per capita (log scale) · y = life expectancy · bubble area = population")
                .font(.caption).foregroundStyle(.secondary)
        }
    }
}

// MARK: - Histogram

struct HistogramChartView: View {
    private struct Bin: Identifiable { let id = UUID(); let range: String; let count: Int }

    private var bins: [Bin] {
        let width = 10.0
        return stride(from: 40.0, to: 100.0, by: width).map { lower in
            Bin(range: "\(Int(lower))s",
                count: SampleData.examScores.filter { $0 >= lower && $0 < lower + width }.count)
        }
    }

    var body: some View {
        Chart(bins) { bin in
            BarMark(x: .value("Score range", bin.range),
                    y: .value("Students", bin.count))
                .foregroundStyle(Theme.accent.gradient)
                .cornerRadius(4)
                .annotation(position: .top) {
                    Text("\(bin.count)").font(.caption.bold()).foregroundStyle(.secondary)
                }
        }
        .chartXAxisLabel("Exam score")
        .chartYAxisLabel("Students")
        .frame(height: 260)
    }
}

// MARK: - Box plot (custom Canvas)

struct BoxPlotChartView: View {
    private struct Group { let name: String; let min: Double; let q1: Double
                           let median: Double; let q3: Double; let max: Double
                           let outliers: [Double] }
    private let groups: [Group] = [
        .init(name: "iOS", min: 58, q1: 72, median: 81, q3: 89, max: 97, outliers: [44]),
        .init(name: "Android", min: 52, q1: 66, median: 75, q3: 84, max: 94, outliers: [38, 99]),
        .init(name: "Web", min: 61, q1: 74, median: 83, q3: 90, max: 98, outliers: []),
        .init(name: "Data", min: 49, q1: 63, median: 78, q3: 88, max: 96, outliers: [31]),
    ]

    var body: some View {
        Canvas { context, size in
            let pad: CGFloat = 34
            let plotW = size.width - pad * 2
            let plotH = size.height - pad * 2
            let step = plotW / CGFloat(groups.count)
            let boxW = step * 0.52
            func y(_ value: Double) -> CGFloat { pad + plotH * CGFloat(1 - value / 105) }

            for i in 0...4 { // gridlines every 25
                let gy = y(Double(i) * 25)
                var line = Path()
                line.move(to: CGPoint(x: pad, y: gy))
                line.addLine(to: CGPoint(x: size.width - pad, y: gy))
                context.stroke(line, with: .color(.secondary.opacity(0.18)), lineWidth: 1)
                context.draw(Text("\(i * 25)").font(.caption2).foregroundColor(.secondary),
                             at: CGPoint(x: pad - 14, y: gy))
            }

            for (index, group) in groups.enumerated() {
                let cx = pad + step * (CGFloat(index) + 0.5)
                let color = Theme.palette[index % Theme.palette.count]

                var whisker = Path()
                whisker.move(to: CGPoint(x: cx, y: y(group.max)))
                whisker.addLine(to: CGPoint(x: cx, y: y(group.min)))
                whisker.move(to: CGPoint(x: cx - boxW / 3, y: y(group.max)))
                whisker.addLine(to: CGPoint(x: cx + boxW / 3, y: y(group.max)))
                whisker.move(to: CGPoint(x: cx - boxW / 3, y: y(group.min)))
                whisker.addLine(to: CGPoint(x: cx + boxW / 3, y: y(group.min)))
                context.stroke(whisker, with: .color(color), lineWidth: 1.6)

                let box = CGRect(x: cx - boxW / 2, y: y(group.q3),
                                 width: boxW, height: y(group.q1) - y(group.q3))
                context.fill(Path(roundedRect: box, cornerRadius: 4),
                             with: .color(color.opacity(0.35)))
                context.stroke(Path(roundedRect: box, cornerRadius: 4),
                               with: .color(color), lineWidth: 1.6)

                var median = Path()
                median.move(to: CGPoint(x: cx - boxW / 2, y: y(group.median)))
                median.addLine(to: CGPoint(x: cx + boxW / 2, y: y(group.median)))
                context.stroke(median, with: .color(color), lineWidth: 3)

                for outlier in group.outliers {
                    let dot = CGRect(x: cx - 3.5, y: y(outlier) - 3.5, width: 7, height: 7)
                    context.fill(Path(ellipseIn: dot), with: .color(Theme.red))
                }
                context.draw(Text(group.name).font(.caption.bold()),
                             at: CGPoint(x: cx, y: size.height - 12))
            }
        }
        .frame(height: 290)
    }
}

// MARK: - Heatmap (activity by day × hour block)

struct HeatmapChartView: View {
    private let days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    private let blocks = ["12a", "4a", "8a", "12p", "4p", "8p"]

    private func intensity(day: Int, block: Int) -> Double {
        // Deterministic pattern: weekday work hours glow, nights stay cold.
        let base: [[Double]] = [
            [0.05, 0.02, 0.45, 0.80, 0.95, 0.40],
            [0.04, 0.02, 0.52, 0.85, 1.00, 0.45],
            [0.06, 0.03, 0.48, 0.78, 0.92, 0.50],
            [0.05, 0.02, 0.55, 0.88, 0.97, 0.55],
            [0.08, 0.03, 0.50, 0.82, 0.85, 0.70],
            [0.25, 0.05, 0.30, 0.55, 0.60, 0.85],
            [0.20, 0.04, 0.22, 0.45, 0.50, 0.60],
        ]
        return base[day][block]
    }

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                Text("").frame(width: 34)
                ForEach(blocks, id: \.self) { block in
                    Text(block).font(.caption2).foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            ForEach(Array(days.enumerated()), id: \.offset) { dayIndex, day in
                HStack(spacing: 6) {
                    Text(day).font(.caption.bold()).frame(width: 34, alignment: .leading)
                    ForEach(0..<blocks.count, id: \.self) { blockIndex in
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Theme.green.opacity(0.08 + intensity(day: dayIndex, block: blockIndex) * 0.92))
                            .frame(height: 34)
                    }
                }
            }
            HStack {
                Text("Less").font(.caption2).foregroundStyle(.secondary)
                ForEach(0..<5, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Theme.green.opacity(0.1 + Double(i) * 0.22))
                        .frame(width: 18, height: 12)
                }
                Text("More").font(.caption2).foregroundStyle(.secondary)
                Spacer()
                Text("Commits by hour").font(.caption2).foregroundStyle(.secondary)
            }
            .padding(.top, 4)
        }
    }
}

// MARK: - Radar / spider

struct RadarChartView: View {
    private let axes = ["DSA", "Swift", "SwiftUI", "Testing", "System Design", "Git"]
    private let you: [Double] = [0.86, 0.92, 0.88, 0.64, 0.72, 0.80]
    private let average: [Double] = [0.62, 0.70, 0.58, 0.66, 0.60, 0.72]

    var body: some View {
        VStack(spacing: 8) {
            Canvas { context, size in
                let centre = CGPoint(x: size.width / 2, y: size.height / 2)
                let radius = min(size.width, size.height) / 2 - 34

                func point(axis: Int, value: Double) -> CGPoint {
                    let angle = -Double.pi / 2 + Double(axis) * 2 * Double.pi / Double(axes.count)
                    return CGPoint(x: centre.x + radius * CGFloat(value) * CGFloat(cos(angle)),
                                   y: centre.y + radius * CGFloat(value) * CGFloat(sin(angle)))
                }

                for ring in 1...4 { // web rings
                    var web = Path()
                    for axis in 0..<axes.count {
                        let p = point(axis: axis, value: Double(ring) / 4)
                        if axis == 0 { web.move(to: p) } else { web.addLine(to: p) }
                    }
                    web.closeSubpath()
                    context.stroke(web, with: .color(.secondary.opacity(0.25)), lineWidth: 1)
                }
                for axis in 0..<axes.count { // spokes + labels
                    var spoke = Path()
                    spoke.move(to: centre)
                    spoke.addLine(to: point(axis: axis, value: 1))
                    context.stroke(spoke, with: .color(.secondary.opacity(0.25)), lineWidth: 1)
                    context.draw(Text(axes[axis]).font(.caption2.bold()),
                                 at: point(axis: axis, value: 1.18))
                }

                func polygon(_ values: [Double], color: Color) {
                    var path = Path()
                    for axis in 0..<axes.count {
                        let p = point(axis: axis, value: values[axis])
                        if axis == 0 { path.move(to: p) } else { path.addLine(to: p) }
                    }
                    path.closeSubpath()
                    context.fill(path, with: .color(color.opacity(0.28)))
                    context.stroke(path, with: .color(color), lineWidth: 2)
                }
                polygon(average, color: Theme.orange)
                polygon(you, color: Theme.accent)
            }
            .frame(height: 290)
            HStack(spacing: 18) {
                Label("You", systemImage: "square.fill").foregroundStyle(Theme.accent)
                Label("Average candidate", systemImage: "square.fill").foregroundStyle(Theme.orange)
            }
            .font(.caption.bold())
        }
    }
}

// MARK: - Treemap (simple squarified-ish strip layout)

struct TreemapChartView: View {
    private struct Tile { let name: String; let share: Double }
    private let tiles: [Tile] = [
        .init(name: "Stocks", share: 38), .init(name: "Mutual Funds", share: 24),
        .init(name: "Bonds", share: 14), .init(name: "Gold", share: 10),
        .init(name: "Crypto", share: 8), .init(name: "Cash", share: 6),
    ]

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height: CGFloat = 270
            // Two rows, widths proportional to share within each row.
            let row1 = Array(tiles.prefix(3)), row2 = Array(tiles.suffix(3))
            VStack(spacing: 4) {
                row(row1, totalWidth: width, height: height * 0.58, offset: 0)
                row(row2, totalWidth: width, height: height * 0.42 - 4, offset: 3)
            }
        }
        .frame(height: 270)
    }

    private func row(_ tiles: [Tile], totalWidth: CGFloat, height: CGFloat, offset: Int) -> some View {
        let total = tiles.reduce(0) { $0 + $1.share }
        return HStack(spacing: 4) {
            ForEach(Array(tiles.enumerated()), id: \.offset) { index, tile in
                ZStack(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Theme.palette[(index + offset) % Theme.palette.count].opacity(0.85))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(tile.name).font(.caption.bold()).foregroundStyle(.white)
                        Text("\(Int(tile.share))%").font(.caption2).foregroundStyle(.white.opacity(0.85))
                    }
                    .padding(8)
                }
                .frame(width: (totalWidth - CGFloat(tiles.count - 1) * 4) * CGFloat(tile.share / total),
                       height: height)
            }
        }
    }
}

// MARK: - Waffle (100 squares = 100%)

struct WaffleChartView: View {
    private let segments: [(name: String, percent: Int)] = [
        ("UPI", 46), ("Cards", 28), ("Net Banking", 14), ("Cash", 12),
    ]

    private func color(forSquare index: Int) -> Color {
        var cumulative = 0
        for (i, segment) in segments.enumerated() {
            cumulative += segment.percent
            if index < cumulative { return Theme.palette[i % Theme.palette.count] }
        }
        return .secondary
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 10),
                      spacing: 4) {
                ForEach(0..<100, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(color(forSquare: index))
                        .aspectRatio(1, contentMode: .fit)
                }
            }
            VStack(alignment: .leading, spacing: 6) {
                ForEach(Array(segments.enumerated()), id: \.offset) { index, segment in
                    HStack(spacing: 8) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Theme.palette[index % Theme.palette.count])
                            .frame(width: 14, height: 14)
                        Text(segment.name).font(.subheadline)
                        Spacer()
                        Text("\(segment.percent)%").font(.subheadline.bold())
                    }
                }
            }
        }
    }
}
