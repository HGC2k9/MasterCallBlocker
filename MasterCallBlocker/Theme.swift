import SwiftUI

enum MCBTheme {
    static let background = Color.black
    static let card = Color(red: 28.0 / 255.0, green: 28.0 / 255.0, blue: 30.0 / 255.0)
    static let cardElevated = Color(red: 44.0 / 255.0, green: 44.0 / 255.0, blue: 46.0 / 255.0)
    static let separator = Color.white.opacity(0.09)
    static let blue = Color(red: 10.0 / 255.0, green: 132.0 / 255.0, blue: 1.0)
    static let green = Color(red: 48.0 / 255.0, green: 209.0 / 255.0, blue: 88.0 / 255.0)
    static let red = Color(red: 1.0, green: 69.0 / 255.0, blue: 58.0 / 255.0)
    static let orange = Color(red: 1.0, green: 159.0 / 255.0, blue: 10.0 / 255.0)
    static let yellow = Color(red: 1.0, green: 214.0 / 255.0, blue: 10.0 / 255.0)
    static let purple = Color(red: 191.0 / 255.0, green: 90.0 / 255.0, blue: 242.0 / 255.0)
}

struct SettingsIconBadge: View {
    let systemName: String
    let color: Color

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(color)
                .frame(width: 28, height: 28)
            Image(systemName: systemName)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
        }
    }
}
