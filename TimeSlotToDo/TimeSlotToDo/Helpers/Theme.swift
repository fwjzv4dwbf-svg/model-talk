import SwiftUI

enum Theme {
    static let background = Color(red: 0.067, green: 0.067, blue: 0.078)
    static let cardBackground = Color(red: 0.114, green: 0.114, blue: 0.133)
    static let accent = Color(red: 0.302, green: 0.286, blue: 0.847)
    static let cardCornerRadius: CGFloat = 18
}

extension View {
    func cardStyle(padding: CGFloat = 16) -> some View {
        self
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: Theme.cardCornerRadius, style: .continuous)
                    .fill(Theme.cardBackground)
            )
    }
}
