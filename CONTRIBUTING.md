# Contributing to ChartGallery

Thanks for helping grow the gallery. ChartGallery is a native SwiftUI app
(iOS 17+, zero third-party dependencies) that shows 30 chart types with
sample data and a short explanation of each one. Contributions that add a
chart type, improve an explanation, or polish accessibility are especially
welcome.

## Run the app

1. Clone the repo.
2. Open `ChartGallery.xcodeproj` in Xcode 15 or later.
3. Pick an iPhone simulator running iOS 17+ and press **⌘R**.

No packages, API keys, or backend are needed — all sample data is built in
and deterministic, so previews look identical on every run. If you prefer
XcodeGen, run `xcodegen generate` to regenerate the project from
`project.yml`.

## Add a new chart type

Every chart is wired up in four places:

1. **Catalogue metadata** — add a case to `ChartKind` and a matching
   `ChartInfo` entry in `Catalogue.all` in `ChartGallery/Models.swift`.
   Fill in `bestFor`, `usedIn`, `howToRead`, and `implementation` in plain
   language; the detail screen renders these as the *Best for / Used in /
   How to read it / Built with* cards.
2. **Chart view** — implement the chart in the file for its category under
   `ChartGallery/Charts/` (`BasicCharts.swift`, `TradingCharts.swift`,
   `DataScienceCharts.swift`, or `BusinessCharts.swift`). Prefer Swift
   Charts marks where they fit; use custom `Canvas` / `Path` rendering only
   where Swift Charts cannot express the chart (as with candlesticks,
   radar, Sankey, and treemap).
3. **Detail routing** — add your view to the `switch info.kind` in
   `ChartGallery/Views/ChartDetailView.swift`. The switch is exhaustive, so
   the compiler will remind you if this step is missed.
4. **README catalogue** — add the chart to the matching category table in
   `README.md` and update the chart count if it changes. If your change
   alters a screen shown in the README, regenerate the screenshots with
   `python3 tools/generate_screenshots.py`.

## Style notes

- Use the semantic colours and card style from `ChartGallery/Theme.swift`
  so charts stay dark-mode friendly.
- Support Dynamic Type and use SF Symbols for icons.
- Keep sample data deterministic — no random values that change between
  runs or previews.
- Add no third-party dependencies; native frameworks only.

## Before opening a pull request

- [ ] The app builds and runs on an iOS 17+ simulator.
- [ ] The new or changed chart looks right in both light and dark mode.
- [ ] Text remains readable at larger Dynamic Type sizes.
- [ ] The README catalogue and chart count are up to date.

## License

By contributing, you agree that your contributions will be licensed under
the MIT License that covers this project (see `LICENSE`).
