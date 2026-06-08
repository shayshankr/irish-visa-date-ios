import SwiftUI

struct OnboardingView: View {
    var onComplete: () -> Void
    @State private var page = 0

    private let pages: [(String, String, String)] = [
        ("🇮🇪", "Irish Visa Expected Date", "Track when your Irish visa decision is expected based on your embassy, VAC location, and submission date."),
        ("🗓", "Know Your Window", "We calculate your exact decision window in working days, accounting for Irish and local public holidays."),
        ("🔔", "Stay Informed", "Set up notifications to be alerted when your window opens, at the midpoint, or if your application seems overdue."),
        ("📊", "Plan Ahead", "Use the Travel Planner to work backwards from your travel date to find the latest safe submission deadline."),
    ]

    var body: some View {
        ZStack {
            Color.darkHeader.ignoresSafeArea()
            VStack(spacing: 32) {
                Spacer()
                TabView(selection: $page) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { i, p in
                        VStack(spacing: 20) {
                            Text(p.0).font(.system(size: 80))
                            Text(p.1).font(.title).fontWeight(.black).foregroundColor(.white).multilineTextAlignment(.center)
                            Text(p.2).font(.body).foregroundColor(Color(red:0.78,green:0.93,blue:0.78)).multilineTextAlignment(.center).padding(.horizontal, 20)
                        }
                        .tag(i)
                    }
                }
                .tabViewStyle(.page).frame(height: 360)

                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { i in
                        Circle().fill(i == page ? Color.white : Color.white.opacity(0.3)).frame(width: 8, height: 8)
                    }
                }

                Button {
                    if page < pages.count - 1 { withAnimation { page += 1 } }
                    else { onComplete() }
                } label: {
                    Text(page < pages.count - 1 ? "Next" : "Get Started")
                        .fontWeight(.bold).foregroundColor(.irishGreenDark)
                        .frame(maxWidth: .infinity).padding()
                        .background(Color.white).clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal, 32)

                if page < pages.count - 1 {
                    Button("Skip", action: onComplete).foregroundColor(.white.opacity(0.6))
                }
                Spacer()
            }
        }
    }
}
