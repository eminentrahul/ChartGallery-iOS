import SwiftUI

struct GalleryView: View {
    @State private var searchText = ""

    private var filtered: [ChartInfo] {
        guard !searchText.isEmpty else { return Catalogue.all }
        return Catalogue.all.filter {
            $0.title.localizedCaseInsensitiveContains(searchText)
                || $0.bestFor.localizedCaseInsensitiveContains(searchText)
                || $0.usedIn.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    ForEach(ChartCategory.allCases) { category in
                        let charts = filtered.filter { $0.category == category }
                        if !charts.isEmpty {
                            section(category: category, charts: charts)
                        }
                    }
                    if filtered.isEmpty {
                        ContentUnavailableView.search(text: searchText)
                            .padding(.top, 40)
                    }
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("ChartGallery")
            .searchable(text: $searchText, prompt: "Search charts — try “trading” or “funnel”")
            .navigationDestination(for: ChartInfo.self) { info in
                ChartDetailView(info: info)
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("\(Catalogue.all.count) chart types, one app 📊")
                .font(.title2.bold())
            Text("Every graph used to display data — from trading candlesticks to data-science box plots. Tap any chart to see it live, learn when to use it, and check how it's built.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private func section(category: ChartCategory, charts: [ChartInfo]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: category.symbol).foregroundStyle(Theme.accent)
                Text(category.rawValue).font(.headline)
                Text("· \(charts.count)").font(.subheadline).foregroundStyle(.secondary)
            }
            Text(category.blurb).font(.caption).foregroundStyle(.secondary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(charts) { info in
                    NavigationLink(value: info) {
                        VStack(alignment: .leading, spacing: 8) {
                            Image(systemName: info.symbol)
                                .font(.title2)
                                .foregroundStyle(Theme.accent)
                            Text(info.title)
                                .font(.subheadline.bold())
                                .foregroundStyle(.primary)
                                .multilineTextAlignment(.leading)
                            Text(info.bestFor)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.leading)
                                .lineLimit(2)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .chartCard()
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
