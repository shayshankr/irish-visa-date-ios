import SwiftUI

private struct FaqItem: Identifiable {
    let id = UUID(); let q: String; let a: String
}

private let FAQ_ITEMS: [FaqItem] = [
    FaqItem(q: "How is the decision window calculated?", a: "Day 1 is your VAC submission date. The embassy receives your file after the VAC transit days. From that receive date, the app adds the minimum and maximum processing working days to give you your window."),
    FaqItem(q: "Are weekends and public holidays counted?", a: "No. The app counts working days only, skipping weekends and public holidays for both Ireland and your host country."),
    FaqItem(q: "Why do processing times vary by visa type?", a: "Join Family and work permit applications require more extensive checks. Short stay tourist visas typically process faster."),
    FaqItem(q: "What if my application seems delayed?", a: "If today falls after your latest decision date, the app will flag your application as potentially overdue. You can contact the Irish Embassy directly using the email shown on the tracker screen."),
    FaqItem(q: "Can I track multiple applications?", a: "Yes. Save each application using the 💾 button and access them all in 'My Applications'."),
    FaqItem(q: "How accurate are the processing times?", a: "Processing times are based on official embassy guidance and community feedback. They are estimates — actual times vary. The app is for planning only."),
    FaqItem(q: "What are transit days?", a: "Transit days are working days from your VAC submission until the Irish Embassy physically receives your file. A VAC in Delhi takes 1 transit day; other cities take 2."),
    FaqItem(q: "What is the decisions page watchdog?", a: "When enabled, the app periodically checks your embassy's published decisions list and notifies you when it changes — helping you know when new decisions have been posted."),
    FaqItem(q: "Can I export my application details?", a: "Yes. Use the Share button on the tracker to share your decision window via any iOS share target (Messages, Mail, WhatsApp, etc.)."),
    FaqItem(q: "Are floating holidays like Eid accurate?", a: "Floating holidays (Eid, Holi, Diwali, Chinese New Year) are approximate based on predictions. Verify against an official calendar each year."),
]

struct FaqView: View {
    var onBack: () -> Void
    @State private var expanded: Set<UUID> = []

    var body: some View {
        VStack(spacing: 0) {
            IrishNavBar(title: "FAQ", onBack: onBack)
            ScrollView {
                VStack(spacing: 10) {
                    ForEach(FAQ_ITEMS) { item in
                        VStack(alignment: .leading, spacing: 0) {
                            Button {
                                if expanded.contains(item.id) { expanded.remove(item.id) }
                                else { expanded.insert(item.id) }
                            } label: {
                                HStack {
                                    Text(item.q).fontWeight(.semibold).foregroundColor(.irishGreenDark)
                                        .multilineTextAlignment(.leading)
                                    Spacer()
                                    Image(systemName: expanded.contains(item.id) ? "chevron.up" : "chevron.down")
                                        .foregroundColor(.irishGreen).font(.caption)
                                }
                                .padding(14)
                            }
                            if expanded.contains(item.id) {
                                Divider().background(Color.dividerGreen)
                                Text(item.a).font(.subheadline).foregroundColor(.textSecondary)
                                    .padding(14)
                            }
                        }
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .shadow(color: .black.opacity(0.05), radius: 3, y: 1)
                    }
                }
                .padding(16)
            }
            .background(Color.irishGreenBg)
        }
    }
}
