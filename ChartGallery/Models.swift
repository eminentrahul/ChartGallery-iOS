import SwiftUI

// MARK: - Catalogue

enum ChartCategory: String, CaseIterable, Identifiable {
    case basics = "Basics"
    case trading = "Trading"
    case dataScience = "Data Science"
    case business = "Business & Product"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .basics: return "chart.bar.fill"
        case .trading: return "chart.line.uptrend.xyaxis"
        case .dataScience: return "function"
        case .business: return "briefcase.fill"
        }
    }

    var blurb: String {
        switch self {
        case .basics: return "The everyday charts every app needs."
        case .trading: return "Price, volume and order-book visuals from trading apps."
        case .dataScience: return "Distribution, correlation and density — the analyst's toolkit."
        case .business: return "Funnels, targets and flows for product & finance dashboards."
        }
    }
}

enum ChartKind: String, CaseIterable, Identifiable {
    case line, area, bar, horizontalBar, groupedBar, stackedBar
    case pie, donut, step, lollipop, sparkline, slope
    case candlestick, ohlc, volumeCombo, depth
    case scatter, bubble, histogram, boxPlot, heatmap, radar, treemap, waffle
    case funnel, waterfall, gauge, rings, sankey, range

    var id: String { rawValue }
}

struct ChartInfo: Identifiable, Hashable {
    let kind: ChartKind
    let title: String
    let category: ChartCategory
    let symbol: String
    let bestFor: String
    let usedIn: String
    let howToRead: String
    let implementation: String

    var id: ChartKind { kind }
}

enum Catalogue {
    static let all: [ChartInfo] = [
        // Basics
        .init(kind: .line, title: "Line Chart", category: .basics, symbol: "chart.line.uptrend.xyaxis",
              bestFor: "Trends over time", usedIn: "Stocks, fitness, analytics",
              howToRead: "Follow the slope: rising = growth, flat = stable, falling = decline. Peaks and dips mark events worth investigating.",
              implementation: "Swift Charts · LineMark + PointMark"),
        .init(kind: .area, title: "Area Chart", category: .basics, symbol: "chart.line.uptrend.xyaxis.circle.fill",
              bestFor: "Volume / magnitude over time", usedIn: "Revenue, traffic, storage",
              howToRead: "Like a line chart, but the filled area emphasises total volume, not just direction.",
              implementation: "Swift Charts · AreaMark with gradient"),
        .init(kind: .bar, title: "Bar Chart", category: .basics, symbol: "chart.bar.fill",
              bestFor: "Comparing categories", usedIn: "Sales by month, survey results",
              howToRead: "Taller bar = larger value. Compare heights; the axis must start at zero to stay honest.",
              implementation: "Swift Charts · BarMark"),
        .init(kind: .horizontalBar, title: "Horizontal Bar", category: .basics, symbol: "chart.bar.xaxis",
              bestFor: "Rankings with long labels", usedIn: "Leaderboards, top products",
              howToRead: "Longer bar = larger value. Best when category names are long or there are many of them.",
              implementation: "Swift Charts · BarMark (x/y swapped)"),
        .init(kind: .groupedBar, title: "Grouped Bar", category: .basics, symbol: "chart.bar.doc.horizontal.fill",
              bestFor: "Comparing sub-groups", usedIn: "This year vs last year",
              howToRead: "Bars sit side-by-side per category; compare within a group first, then across groups.",
              implementation: "Swift Charts · BarMark + position(by:)"),
        .init(kind: .stackedBar, title: "Stacked Bar", category: .basics, symbol: "chart.bar.fill",
              bestFor: "Part-to-whole over categories", usedIn: "Revenue mix, traffic sources",
              howToRead: "Total height = the whole; each coloured segment is one part of it.",
              implementation: "Swift Charts · BarMark + foregroundStyle(by:)"),
        .init(kind: .pie, title: "Pie Chart", category: .basics, symbol: "chart.pie.fill",
              bestFor: "Share of a whole (few slices)", usedIn: "Market share, budget split",
              howToRead: "Slice angle = share. Keep it to ~5 slices; beyond that a bar chart reads better.",
              implementation: "Swift Charts · SectorMark (iOS 17)"),
        .init(kind: .donut, title: "Donut Chart", category: .basics, symbol: "circle.circle.fill",
              bestFor: "Share of a whole + a headline number", usedIn: "Storage, portfolio allocation",
              howToRead: "Same as pie, but the hollow centre carries the total or the key metric.",
              implementation: "Swift Charts · SectorMark innerRadius"),
        .init(kind: .step, title: "Step Chart", category: .basics, symbol: "chart.line.flattrend.xyaxis",
              bestFor: "Values that change at points in time", usedIn: "Pricing tiers, interest rates, inventory",
              howToRead: "The value holds flat, then jumps. The vertical jump is the moment it changed.",
              implementation: "Swift Charts · LineMark interpolation .stepEnd"),
        .init(kind: .lollipop, title: "Lollipop Chart", category: .basics, symbol: "chart.dots.scatter",
              bestFor: "Ranking with less ink than bars", usedIn: "Scores, ratings, benchmarks",
              howToRead: "Dot position = value; the thin stem just guides your eye to the axis.",
              implementation: "Swift Charts · BarMark (thin) + PointMark"),
        .init(kind: .sparkline, title: "Sparkline", category: .basics, symbol: "waveform.path.ecg",
              bestFor: "Mini trend inside a card or list row", usedIn: "Watchlists, KPI cards, widgets",
              howToRead: "No axes — shape only. It answers 'which direction?' at a glance.",
              implementation: "Swift Charts · LineMark, axes hidden"),
        .init(kind: .slope, title: "Slope / Dumbbell", category: .basics, symbol: "arrow.up.right",
              bestFor: "Before → after change", usedIn: "A/B tests, rank changes, price moves",
              howToRead: "Each line connects start to end; steepness = size of change, direction = gain or loss.",
              implementation: "Swift Charts · LineMark per series"),

        // Trading
        .init(kind: .candlestick, title: "Candlestick Chart", category: .trading, symbol: "chart.bar.fill",
              bestFor: "Open / High / Low / Close per period", usedIn: "Every trading app (Zerodha, Groww, TradingView)",
              howToRead: "Body = open→close (green up, red down); wicks = high/low extremes. Long wicks = rejection of those prices.",
              implementation: "Custom SwiftUI · Canvas"),
        .init(kind: .ohlc, title: "OHLC Bar Chart", category: .trading, symbol: "chart.bar.xaxis",
              bestFor: "Same OHLC data, minimal style", usedIn: "Classic charting, Bloomberg-style views",
              howToRead: "Vertical line = high→low; left tick = open, right tick = close.",
              implementation: "Custom SwiftUI · Canvas"),
        .init(kind: .volumeCombo, title: "Price + Volume Combo", category: .trading, symbol: "chart.line.uptrend.xyaxis",
              bestFor: "Confirming moves with traded volume", usedIn: "Trading dashboards",
              howToRead: "Price line on top, volume bars below. A breakout on high volume is more trustworthy than one on thin volume.",
              implementation: "Swift Charts · LineMark + BarMark, dual scale"),
        .init(kind: .depth, title: "Market Depth Chart", category: .trading, symbol: "chart.xyaxis.line",
              bestFor: "Order-book supply vs demand", usedIn: "Exchanges, order-book screens",
              howToRead: "Green wall = cumulative buy orders below price; red wall = sell orders above. Steeper walls = stronger support/resistance.",
              implementation: "Swift Charts · AreaMark (cumulative)"),

        // Data science
        .init(kind: .scatter, title: "Scatter Plot", category: .dataScience, symbol: "chart.dots.scatter",
              bestFor: "Correlation between two variables", usedIn: "ML exploration, experiments",
              howToRead: "Each dot is one observation. An upward cloud = positive correlation; a shapeless cloud = none.",
              implementation: "Swift Charts · PointMark + trend RuleMark"),
        .init(kind: .bubble, title: "Bubble Chart", category: .dataScience, symbol: "circle.grid.3x3.fill",
              bestFor: "Three variables at once (x, y, size)", usedIn: "Market maps, Gapminder-style stories",
              howToRead: "Position gives two variables; bubble area gives the third. Compare areas, not diameters.",
              implementation: "Custom SwiftUI · Canvas"),
        .init(kind: .histogram, title: "Histogram", category: .dataScience, symbol: "chart.bar.fill",
              bestFor: "Distribution of one variable", usedIn: "Exam scores, latency, returns",
              howToRead: "Bars are value ranges (bins); height = how many observations fell in that range. Shape reveals skew and outliers.",
              implementation: "Swift Charts · BarMark over computed bins"),
        .init(kind: .boxPlot, title: "Box Plot", category: .dataScience, symbol: "chart.bar.doc.horizontal",
              bestFor: "Spread, median and outliers per group", usedIn: "A/B analysis, salary bands, QA metrics",
              howToRead: "Box = middle 50% (Q1–Q3), line inside = median, whiskers = typical range, dots beyond = outliers.",
              implementation: "Custom SwiftUI · Canvas"),
        .init(kind: .heatmap, title: "Heatmap", category: .dataScience, symbol: "square.grid.3x3.fill",
              bestFor: "Intensity across two dimensions", usedIn: "GitHub contributions, activity by hour/day",
              howToRead: "Darker cell = higher value. Scan for hot spots and cold bands.",
              implementation: "Custom SwiftUI · LazyVGrid"),
        .init(kind: .radar, title: "Radar / Spider Chart", category: .dataScience, symbol: "hexagon.fill",
              bestFor: "Comparing profiles across many axes", usedIn: "Player stats, skills, product scores",
              howToRead: "Each spoke is one metric; the polygon's shape is the profile. Overlay two polygons to compare.",
              implementation: "Custom SwiftUI · Path + Canvas grid"),
        .init(kind: .treemap, title: "Treemap", category: .dataScience, symbol: "square.grid.2x2.fill",
              bestFor: "Hierarchical part-to-whole", usedIn: "Disk usage, portfolio weights, budgets",
              howToRead: "Rectangle area = share. Big tiles dominate; colour can encode a second metric like growth.",
              implementation: "Custom SwiftUI · squarified layout"),
        .init(kind: .waffle, title: "Waffle Chart", category: .dataScience, symbol: "square.grid.3x3.fill",
              bestFor: "Percentages people can count", usedIn: "Surveys, progress, infographics",
              howToRead: "100 squares = 100%. Coloured squares are the share — easier to read than pie angles.",
              implementation: "Custom SwiftUI · LazyVGrid"),

        // Business
        .init(kind: .funnel, title: "Funnel Chart", category: .business, symbol: "line.3.horizontal.decrease.circle.fill",
              bestFor: "Conversion through stages", usedIn: "Signup flows, sales pipelines",
              howToRead: "Each stage is narrower than the last; the biggest drop between stages is your biggest leak.",
              implementation: "Custom SwiftUI · trapezoid shapes"),
        .init(kind: .waterfall, title: "Waterfall Chart", category: .business, symbol: "chart.bar.fill",
              bestFor: "How a total is built up / torn down", usedIn: "Profit bridges, cash-flow, variance analysis",
              howToRead: "Floating bars add (green) or subtract (red) step by step from start total to end total.",
              implementation: "Swift Charts · BarMark yStart/yEnd"),
        .init(kind: .gauge, title: "Gauge Chart", category: .business, symbol: "gauge",
              bestFor: "One KPI against a target range", usedIn: "Speed, score, capacity, health",
              howToRead: "Needle position inside coloured zones: red = danger, amber = watch, green = healthy.",
              implementation: "Custom SwiftUI · trimmed arcs"),
        .init(kind: .rings, title: "Progress Rings", category: .business, symbol: "circle.circle",
              bestFor: "Goal completion (1–3 metrics)", usedIn: "Apple Watch activity, habit apps",
              howToRead: "Full ring = 100% of goal. Rings close clockwise from the top.",
              implementation: "Custom SwiftUI · Circle trim"),
        .init(kind: .sankey, title: "Sankey / Flow Diagram", category: .business, symbol: "arrow.triangle.branch",
              bestFor: "How quantities flow between stages", usedIn: "Energy, budgets, user journeys, money flow",
              howToRead: "Band thickness = amount flowing. Follow a band to see where that share ends up.",
              implementation: "Custom SwiftUI · bezier bands"),
        .init(kind: .range, title: "Range / Error Bar", category: .business, symbol: "arrow.up.and.down",
              bestFor: "Uncertainty and min–max bands", usedIn: "Forecasts, temperature ranges, experiments",
              howToRead: "Bar spans low→high; the dot is the estimate. Wider bar = more uncertainty.",
              implementation: "Swift Charts · BarMark yStart/yEnd + PointMark"),
    ]

    static func charts(in category: ChartCategory) -> [ChartInfo] {
        all.filter { $0.category == category }
    }
}

// MARK: - Sample data (swap these for your API models)

struct DataPoint: Identifiable {
    let id = UUID()
    let label: String
    let value: Double
    var series: String = ""
}

struct Candle: Identifiable {
    let id = UUID()
    let day: Int
    let open: Double
    let high: Double
    let low: Double
    let close: Double
    let volume: Double
    var isUp: Bool { close >= open }
}

enum SampleData {
    static let months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun",
                         "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]

    static let revenue: [DataPoint] = zip(months, [42, 55, 48, 70, 66, 82, 78, 91, 85, 98, 104, 118])
        .map { DataPoint(label: $0.0, value: Double($0.1)) }

    static let signups: [DataPoint] = zip(months, [18, 24, 21, 30, 28, 36, 34, 41, 39, 45, 49, 54])
        .map { DataPoint(label: $0.0, value: Double($0.1)) }

    static let categories: [DataPoint] = [
        .init(label: "iOS", value: 46), .init(label: "Android", value: 38),
        .init(label: "Web", value: 27), .init(label: "macOS", value: 14),
        .init(label: "Watch", value: 9),
    ]

    static let share: [DataPoint] = [
        .init(label: "Stocks", value: 45), .init(label: "Mutual Funds", value: 25),
        .init(label: "Gold", value: 15), .init(label: "Crypto", value: 10),
        .init(label: "Cash", value: 5),
    ]

    static let grouped: [DataPoint] = {
        let quarters = ["Q1", "Q2", "Q3", "Q4"]
        let lastYear = [30.0, 42, 38, 50]
        let thisYear = [44.0, 52, 61, 74]
        return zip(quarters, lastYear).map { DataPoint(label: $0.0, value: $0.1, series: "2025") }
             + zip(quarters, thisYear).map { DataPoint(label: $0.0, value: $0.1, series: "2026") }
    }()

    static let stacked: [DataPoint] = {
        let sources: [(String, [Double])] = [
            ("Organic", [22, 26, 30, 34, 38, 42]),
            ("Ads",     [14, 16, 15, 19, 21, 24]),
            ("Referral",[8, 9, 11, 10, 13, 15]),
        ]
        return sources.flatMap { name, values in
            zip(Array(months.prefix(6)), values).map { DataPoint(label: $0.0, value: $0.1, series: name) }
        }
    }()

    /// Deterministic pseudo-random candles so previews look identical every run.
    static let candles: [Candle] = {
        var price = 1240.0
        var result: [Candle] = []
        var seed: UInt64 = 42
        func next() -> Double { // tiny LCG, no imports needed
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return Double((seed >> 33) % 1000) / 1000.0
        }
        for day in 1...28 {
            let drift = (next() - 0.44) * 46
            let open = price
            let close = price + drift
            let high = max(open, close) + next() * 18
            let low = min(open, close) - next() * 18
            let volume = 40 + next() * 90 + abs(drift)
            result.append(Candle(day: day, open: open, high: high, low: low, close: close, volume: volume))
            price = close
        }
        return result
    }()

    static let scatter: [(x: Double, y: Double)] = {
        var seed: UInt64 = 7
        func next() -> Double {
            seed = seed &* 2862933555777941757 &+ 3037000493
            return Double((seed >> 33) % 1000) / 1000.0
        }
        return (0..<60).map { _ in
            let x = next() * 10
            return (x: x, y: 1.6 * x + next() * 6)
        }
    }()

    static let examScores: [Double] = [
        42, 48, 51, 53, 55, 56, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69,
        70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 86, 88, 90, 93, 96,
    ]
}
