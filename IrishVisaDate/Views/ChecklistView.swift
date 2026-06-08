import SwiftUI

private struct ChecklistItem: Identifiable {
    let id = UUID(); let text: String; var checked = false
}

private func itemsFor(_ visaType: VisaType) -> [ChecklistItem] {
    var common = [
        "Valid passport (6+ months beyond travel)",
        "Completed visa application form",
        "Two recent passport-size photographs",
        "Proof of travel health insurance",
        "Travel itinerary and flight details",
        "Proof of accommodation in Ireland",
        "Sufficient funds evidence (bank statements)",
        "Cover letter explaining purpose of visit",
    ]
    switch visaType {
    case .study:
        common += ["Letter of acceptance from Irish institution","Proof of fee payment","Proof of English proficiency"]
    case .joinFamily:
        common += ["Sponsor's Irish Residence Permit","Marriage/birth certificate","Sponsor's proof of income"]
    case .workPermit, .workingHoliday:
        common += ["Employment contract or job offer letter","Employer cover letter","Educational qualifications"]
    case .transit:
        common += ["Onward ticket / proof of transit","Visa for destination country (if required)"]
    default: break
    }
    return common.map { ChecklistItem(text: $0) }
}

struct ChecklistView: View {
    let visaType: VisaType
    var onBack: () -> Void
    @State private var items: [ChecklistItem] = []

    var body: some View {
        VStack(spacing: 0) {
            IrishNavBar(title: "Document Checklist", onBack: onBack)
            ScrollView {
                VStack(spacing: 14) {
                    AccentCard(title: "📋  \(visaType.label.uppercased()) — REQUIRED DOCUMENTS", accentColor: .irishGreen) {
                        ForEach(items.indices, id: \.self) { i in
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: items[i].checked ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(items[i].checked ? .irishGreen : .textSecondary)
                                    .font(.title3)
                                Text(items[i].text).font(.subheadline)
                                    .foregroundColor(items[i].checked ? .irishGreen : .irishGreenDark)
                                    .strikethrough(items[i].checked)
                                Spacer()
                            }
                            .contentShape(Rectangle())
                            .onTapGesture { items[i].checked.toggle() }
                            .padding(.vertical, 4)
                            if i < items.count - 1 { Divider().background(Color.dividerGreen) }
                        }
                        let done = items.filter(\.checked).count
                        if done == items.count && !items.isEmpty {
                            Spacer().frame(height: 8)
                            Text("✅ All \(done) items checked — you're ready to apply!")
                                .fontWeight(.bold).foregroundColor(.irishGreen).font(.subheadline)
                        } else {
                            Text("\(done) / \(items.count) items checked")
                                .font(.caption).foregroundColor(.textSecondary)
                        }
                    }
                    .padding(.horizontal, 16).padding(.top, 16)
                }
                .padding(.bottom, 20)
            }
            .background(Color.irishGreenBg)
        }
        .onAppear { items = itemsFor(visaType) }
    }
}
