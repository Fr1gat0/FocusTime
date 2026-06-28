import SwiftUI

/// A small fixed palette for project colors. Storing a hex string (rather than a
/// SwiftUI `Color`) keeps the model simple and CloudKit-friendly, and avoids the
/// fiddly `Color` → components conversion.
enum ProjectPalette {
    static let defaultHex = "EB5C5C"
    static let hexes = [
        "EB5C5C", "E8954A", "E8C84A", "5BBF6A",
        "4AB0E8", "6A6CE8", "B05BE8", "E85BB0",
    ]

    /// Pick the next palette color in rotation for a new project.
    static func color(forIndex index: Int) -> String {
        hexes[index % hexes.count]
    }
}

extension Color {
    /// Create a color from a 6-digit RRGGBB hex string.
    init(hex: String) {
        var value: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&value)
        self = Color(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }
}
