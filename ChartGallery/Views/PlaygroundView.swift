import SwiftUI
import Charts
import UIKit

/// Chart Playground — edit the data, switch the chart type, tweak the style,
/// and watch everything redraw live. The Swift Charts code for the current
/// setup is generated at the bottom, ready to copy into your own app.
struct PlaygroundView: View {

    // MARK: State

    private struct Point: Identifiable, Equatable {
        let id = UUID()
        var label: String
        var value: Double
    }

    private enum Style: String, CaseIterable, Identifiable {
        case line = "Line"
        case area = "Area"
        case bar = "Bar"
        case horizontalBar = "H-Bar"
        case pie = "Pie"
        case donut = "Donut"
        case lollipop = "Lollipop"
        case step = "Step"

        var id: String { rawValue }
        var symbol: String {
            switch self {
            case .line: return "chart.line.uptrend.xyaxis"
            case .area: return "chart.line.uptrend.xyaxis.circle.fill"
            case .bar: return "chart.bar.fill"
            case .horizontalBar: return "chart.bar.xaxis"
            case .pie: return "chart.pie.fill"
            case .donut: return "circle.circle.fill"
            case .lollipop: return "chart.dots.scatter"
            case .step: return "chart.line.flattrend.xyaxis"
            }
        }
    }

    private struct Preset: Identifiable {
        let id = UUID()
        let name: String
        let points: [(String, Double)]
    }

    private let presets: [Preset] = [
        .init(name: "Revenue", points: [("Jan", 42), ("Feb", 55), ("Mar", 48),
                                        ("Apr", 70), ("May", 66), ("Jun", 82)]),
        .init(name: "Stock price", points: [("Mon", 118), ("Tue", 124), ("Wed", 121),
                                            ("Thu", 132), ("Fri", 129), ("Sat", 138)]),
        .init(name: "Screen time (hrs)", points: [("Mon", 5), ("Tue", 7), ("Wed", 6),
                                                  ("Thu", 8), ("Fri", 9), ("Sat", 11)]),
        .init(name: "Portfolio %", points: [("Stocks", 45), ("MFs", 25), ("Gold", 15),
                                            ("Crypto", 10), ("Cash", 5)]),
    ]

    @State private var points: [Point] = [
        .init(label: "Jan", value: 42), .init(label: "Feb", value: 55),
        .init(label: "Mar", value: 48), .init(label: "Apr", value: 70),
        .init(label: "May", value: 66), .init(label: "Jun", value: 82),
    ]
    @State private var style: Style = .bar
    @State private var color: Color = Theme.accent
    @State private var smoothCurves = true
    @State private var showValues = true
    @State private var showGrid = true
    @State private var copied = false

    private var maxValue: Double { max(points.map(\.value).max() ?? 100, 10) }
    private var sliderCeiling: Double { max(100, (maxValue * 1.4).rounded()) }

    // MARK: Body

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Edit the values, switch the chart, tweak the style — everything redraws live.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    chartCard
                    statsRow
                    stylePicker
                    dataEditor
                    optionsCard
                    codeCard
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Playground")
            .toolbar {
                Menu {
                    ForEach(presets) { preset in
                        Button(preset.name) { load(preset) }
                    }
                } label: {
                    Label("Presets", systemImage: "square.stack.3d.up")
                }
            }
        }
    }

    // MARK: Chart

    private var chartCard: some View {
        chart
            .frame(height: 280)
            .animation(.snappy, value: points)
            .animation(.snappy, value: style)
            .chartCard()
    }

    @ViewBuilder private var chart: some View {
        switch style {
        case .line:
            Chart(points) { point in
                LineMark(x: .value("Label", point.label), y: .value("Value", point.value))
                    .interpolationMethod(smoothCurves ? .catmullRom : .linear)
                    .foregroundStyle(color)
                    .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                PointMark(x: .value("Label", point.label), y: .value("Value", point.value))
                    .foregroundStyle(color)
                    .annotation(position: .top) { valueLabel(point) }
            }
            .chartYAxis(showGrid ? .automatic : .hidden)

        case .area:
            Chart(points) { point in
                AreaMark(x: .value("Label", point.label), y: .value("Value", point.value))
                    .interpolationMethod(smoothCurves ? .catmullRom : .linear)
                    .foregroundStyle(LinearGradient(colors: [color.opacity(0.55), color.opacity(0.05)],
                                                    startPoint: .top, endPoint: .bottom))
                LineMark(x: .value("Label", point.label), y: .value("Value", point.value))
                    .interpolationMethod(smoothCurves ? .catmullRom : .linear)
                    .foregroundStyle(color)
                    .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
            }
            .chartYAxis(showGrid ? .automatic : .hidden)

        case .bar:
            Chart(points) { point in
                BarMark(x: .value("Label", point.label), y: .value("Value", point.value))
                    .foregroundStyle(color.gradient)
                    .cornerRadius(6)
                    .annotation(position: .top) { valueLabel(point) }
            }
            .chartYAxis(showGrid ? .automatic : .hidden)

        case .horizontalBar:
            Chart(points) { point in
                BarMark(x: .value("Value", point.value), y: .value("Label", point.label))
                    .foregroundStyle(color.gradient)
                    .cornerRadius(6)
                    .annotation(position: .trailing) { valueLabel(point) }
            }
            .chartXAxis(showGrid ? .automatic : .hidden)

        case .pie, .donut:
            Chart(points) { point in
                SectorMark(angle: .value("Value", point.value),
                           innerRadius: .ratio(style == .donut ? 0.62 : 0.0),
                           angularInset: 1.5)
                    .cornerRadius(5)
                    .foregroundStyle(by: .value("Label", point.label))
            }
            .chartForegroundStyleScale(domain: points.map(\.label), range: Theme.palette)

        case .lollipop:
            Chart(points) { point in
                BarMark(x: .value("Label", point.label), y: .value("Value", point.value),
                        width: .fixed(3))
                    .foregroundStyle(color.opacity(0.5))
                    .cornerRadius(2)
                PointMark(x: .value("Label", point.label), y: .value("Value", point.value))
                    .foregroundStyle(color)
                    .symbolSize(150)
                    .annotation(position: .top) { valueLabel(point) }
            }
            .chartYAxis(showGrid ? .automatic : .hidden)

        case .step:
            Chart(points) { point in
                LineMark(x: .value("Label", point.label), y: .value("Value", point.value))
                    .interpolationMethod(.stepEnd)
                    .foregroundStyle(color)
                    .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                AreaMark(x: .value("Label", point.label), y: .value("Value", point.value))
                    .interpolationMethod(.stepEnd)
                    .foregroundStyle(color.opacity(0.12))
            }
            .chartYAxis(showGrid ? .automatic : .hidden)
        }
    }

    @ViewBuilder private func valueLabel(_ point: Point) -> some View {
        if showValues {
            Text("\(Int(point.value))")
                .font(.caption2.bold())
                .foregroundStyle(.secondary)
        }
    }

    // MARK: Stats

    private var statsRow: some View {
        let values = points.map(\.value)
        let total = values.reduce(0, +)
        let average = values.isEmpty ? 0 : total / Double(values.count)
        let change = (values.first ?? 0) == 0 ? 0
            : ((values.last ?? 0) - (values.first ?? 0)) / (values.first ?? 1) * 100

        return HStack(spacing: 10) {
            stat("Total", "\(Int(total))")
            stat("Average", String(format: "%.1f", average))
            stat("Max", "\(Int(values.max() ?? 0))")
            stat("Change", String(format: "%+.0f%%", change),
                 color: change >= 0 ? Theme.green : Theme.red)
        }
    }

    private func stat(_ title: String, _ value: String, color: Color = .primary) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.headline).foregroundStyle(color)
            Text(title).font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color(.secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    // MARK: Controls

    private var stylePicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Chart type").font(.headline)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Style.allCases) { option in
                        Button {
                            withAnimation(.snappy) { style = option }
                        } label: {
                            Label(option.rawValue, systemImage: option.symbol)
                                .font(.subheadline.bold())
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(style == option ? color : Color(.secondarySystemGroupedBackground),
                                            in: Capsule())
                                .foregroundStyle(style == option ? .white : .primary)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var dataEditor: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Data").font(.headline)
                Spacer()
                Button {
                    withAnimation(.snappy) { randomize() }
                } label: {
                    Label("Randomize", systemImage: "shuffle").font(.caption.bold())
                }
                Button {
                    withAnimation(.snappy) { load(presets[0]) }
                } label: {
                    Label("Reset", systemImage: "arrow.counterclockwise").font(.caption.bold())
                }
            }

            ForEach($points) { $point in
                HStack(spacing: 10) {
                    TextField("Label", text: $point.label)
                        .font(.subheadline.bold())
                        .frame(width: 74)
                        .textFieldStyle(.roundedBorder)
                    Slider(value: $point.value, in: 0...sliderCeiling, step: 1)
                        .tint(color)
                    Text("\(Int(point.value))")
                        .font(.subheadline.monospacedDigit().bold())
                        .frame(width: 36, alignment: .trailing)
                    Button(role: .destructive) {
                        withAnimation(.snappy) { points.removeAll { $0.id == point.id } }
                    } label: {
                        Image(systemName: "minus.circle.fill").foregroundStyle(Theme.red)
                    }
                    .disabled(points.count <= 2)
                }
            }

            Button {
                withAnimation(.snappy) {
                    points.append(Point(label: "New", value: (maxValue * 0.6).rounded()))
                }
            } label: {
                Label("Add data point", systemImage: "plus.circle.fill")
                    .font(.subheadline.bold())
            }
            .disabled(points.count >= 12)
        }
        .chartCard()
    }

    private var optionsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Style").font(.headline)
            ColorPicker("Chart colour", selection: $color, supportsOpacity: false)
            Toggle("Smooth curves", isOn: $smoothCurves)
            Toggle("Show values", isOn: $showValues)
            Toggle("Show grid", isOn: $showGrid)
        }
        .chartCard()
    }

    // MARK: Generated code

    private var codeCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Your Swift Charts code", systemImage: "curlybraces")
                    .font(.headline)
                Spacer()
                Button {
                    UIPasteboard.general.string = generatedCode
                    copied = true
                } label: {
                    Label(copied ? "Copied!" : "Copy",
                          systemImage: copied ? "checkmark" : "doc.on.doc")
                        .font(.caption.bold())
                }
            }
            Text(generatedCode)
                .font(.caption.monospaced())
                .foregroundStyle(.secondary)
                .textSelection(.enabled)
        }
        .chartCard()
        .onChange(of: points) { _, _ in copied = false }
        .onChange(of: style) { _, _ in copied = false }
    }

    private var generatedCode: String {
        let dataLines = points
            .map { "    (\"\($0.label)\", \(Int($0.value)))" }
            .joined(separator: ",\n")
        let mark: String
        switch style {
        case .line:
            mark = """
                    LineMark(x: .value("Label", point.0),
                             y: .value("Value", point.1))
                        .interpolationMethod(.\(smoothCurves ? "catmullRom" : "linear"))
            """
        case .area:
            mark = """
                    AreaMark(x: .value("Label", point.0),
                             y: .value("Value", point.1))
                        .interpolationMethod(.\(smoothCurves ? "catmullRom" : "linear"))
            """
        case .bar:
            mark = """
                    BarMark(x: .value("Label", point.0),
                            y: .value("Value", point.1))
                        .cornerRadius(6)
            """
        case .horizontalBar:
            mark = """
                    BarMark(x: .value("Value", point.1),
                            y: .value("Label", point.0))
                        .cornerRadius(6)
            """
        case .pie, .donut:
            mark = """
                    SectorMark(angle: .value("Value", point.1),
                               innerRadius: .ratio(\(style == .donut ? "0.62" : "0.0")),
                               angularInset: 1.5)
                        .foregroundStyle(by: .value("Label", point.0))
            """
        case .lollipop:
            mark = """
                    BarMark(x: .value("Label", point.0),
                            y: .value("Value", point.1), width: .fixed(3))
                    PointMark(x: .value("Label", point.0),
                              y: .value("Value", point.1))
            """
        case .step:
            mark = """
                    LineMark(x: .value("Label", point.0),
                             y: .value("Value", point.1))
                        .interpolationMethod(.stepEnd)
            """
        }
        return """
        import SwiftUI
        import Charts

        let data: [(String, Double)] = [
        \(dataLines)
        ]

        Chart(data, id: \\.0) { point in
        \(mark)
        }
        .frame(height: 280)
        """
    }

    // MARK: Actions

    private func load(_ preset: Preset) {
        points = preset.points.map { Point(label: $0.0, value: $0.1) }
    }

    private func randomize() {
        for index in points.indices {
            points[index].value = Double.random(in: 8...sliderCeiling).rounded()
        }
    }
}

#Preview {
    PlaygroundView()
}
