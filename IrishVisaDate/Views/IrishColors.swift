import SwiftUI

extension Color {
    static let irishGreenBg    = Color(red: 0.94, green: 0.97, blue: 0.94)
    static let irishGreenDark  = Color(red: 0.024, green: 0.20, blue: 0.125)
    static let irishGreen      = Color(red: 0.18, green: 0.49, blue: 0.20)
    static let irishGreenLight = Color(red: 0.30, green: 0.69, blue: 0.31)
    static let irishOrange     = Color(red: 1.0, green: 0.56, blue: 0.0)
    static let statusRed       = Color(red: 0.78, green: 0.16, blue: 0.16)
    static let statusAmber     = Color(red: 1.0, green: 0.60, blue: 0.0)
    static let textSecondary   = Color(red: 0.44, green: 0.44, blue: 0.44)
    static let textHint        = Color(red: 0.60, green: 0.60, blue: 0.60)
    static let surfaceCard     = Color.white
    static let dividerGreen    = Color.irishGreen.opacity(0.15)
    static let darkHeader      = Color(red: 0.024, green: 0.20, blue: 0.125)
}

struct AccentCard<Content: View>: View {
    let title: String
    let accentColor: Color
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) {
                Rectangle().fill(accentColor).frame(width: 4)
                Text(title)
                    .font(.caption).fontWeight(.black)
                    .foregroundColor(accentColor)
                    .padding(.horizontal, 12).padding(.vertical, 10)
                Spacer()
            }
            Divider().background(accentColor.opacity(0.3))
            VStack(alignment: .leading, spacing: 8) {
                content()
            }
            .padding(14)
        }
        .background(Color.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
    }
}

struct QuickActionButton: View {
    let icon: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(icon).font(.title2)
                Text(label).font(.caption2).fontWeight(.semibold)
                    .foregroundColor(.irishGreenDark)
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .shadow(color: .black.opacity(0.06), radius: 3, y: 1)
        }
    }
}

struct IrishNavBar: View {
    let title: String
    let onBack: () -> Void

    var body: some View {
        ZStack {
            Color.darkHeader.ignoresSafeArea(edges: .top)
            HStack {
                Button(action: onBack) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("Back")
                    }
                    .foregroundColor(.irishGreenLight)
                    .font(.subheadline)
                }
                Spacer()
                Text(title)
                    .font(.headline).fontWeight(.heavy)
                    .foregroundColor(.white)
                Spacer()
                Color.clear.frame(width: 60)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .frame(height: 52)
    }
}
