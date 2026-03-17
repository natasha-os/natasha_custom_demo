import SwiftUI

extension Color {
    // MARK: - Primary Brand
    static let brandPurple = Color(hex: "5B4BDB")
    static let brandPurpleDark = Color(hex: "4338CA")
    static let brandPurpleLight = Color(hex: "EDE9FE")

    // MARK: - Backgrounds
    static let appBackground = Color.white
    static let sectionBackground = Color(hex: "F7F8FC")
    static let cardBackground = Color.white

    // MARK: - Borders & Dividers
    static let cardBorder = Color(hex: "E5E7F0")
    static let borderSubtle = Color(hex: "ECEEF4")

    // MARK: - Text
    static let primaryText = Color(hex: "111827")
    static let secondaryText = Color(hex: "5B6475")
    static let tertiaryText = Color(hex: "9CA3B4")

    // MARK: - Semantic
    static let successGreen = Color(hex: "16A34A")
    static let warningAmber = Color(hex: "F59E0B")
    static let errorRed = Color(hex: "EF4444")

    // MARK: - Gradients
    static var featuredCardGradient: LinearGradient {
        LinearGradient(colors: [.brandPurple, .brandPurpleDark],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}
