import SwiftUI

/// Central design tokens so every chart screen looks like one app.
enum Theme {
    static let accent = Color(red: 0.35, green: 0.34, blue: 0.98)   // indigo
    static let teal   = Color(red: 0.05, green: 0.75, blue: 0.72)
    static let green  = Color(red: 0.13, green: 0.77, blue: 0.37)
    static let red    = Color(red: 0.94, green: 0.27, blue: 0.27)
    static let orange = Color(red: 0.98, green: 0.57, blue: 0.24)
    static let pink   = Color(red: 0.93, green: 0.28, blue: 0.60)
    static let yellow = Color(red: 0.92, green: 0.70, blue: 0.03)

    /// Categorical palette reused by pie, treemap, waffle, radar, …
    static let palette: [Color] = [accent, teal, orange, pink, green, yellow, red,
                                   Color(red: 0.45, green: 0.75, blue: 0.98)]

    static let cardRadius: CGFloat = 18
}

extension View {
    /// Standard card surface used across the gallery.
    func chartCard() -> some View {
        self
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground),
                        in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
    }
}
