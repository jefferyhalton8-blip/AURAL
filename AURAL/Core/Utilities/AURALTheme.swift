import SwiftUI

enum AURALTheme {
    static let accent = Color(red: 0.55, green: 0.37, blue: 0.96)
    static let accentSoft = Color(red: 0.55, green: 0.37, blue: 0.96).opacity(0.18)
    static let background = Color(red: 0.05, green: 0.05, blue: 0.07)
    static let elevated = Color(red: 0.10, green: 0.10, blue: 0.13)
    static let elevatedSecondary = Color(red: 0.14, green: 0.14, blue: 0.18)
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.68)
    static let textTertiary = Color.white.opacity(0.42)
    static let divider = Color.white.opacity(0.10)
    static let danger = Color(red: 0.95, green: 0.36, blue: 0.42)

    static let cornerRadius: CGFloat = 18
    static let smallCornerRadius: CGFloat = 12
}

extension View {
    func auralCardBackground() -> some View {
        self
            .background(AURALTheme.elevated)
            .clipShape(RoundedRectangle(cornerRadius: AURALTheme.cornerRadius, style: .continuous))
    }
}
