import SwiftUI
import SafariServices

struct VisaRefusedView: View {
    var onBack: () -> Void

    @State private var refusalDate: Date? = nil
    @State private var showPicker = false
    @State private var showSafari = false
    @State private var checkedItems: Set<Int> = []

    private let checklist = [
        "Refusal reasons addressed in cover letter",
        "6 months of bank statements included",
        "Employment / income proof attached",
        "Full itinerary and accommodation details",
        "Return ticket or travel schedule",
        "Ties to home country evidenced",
        "Passport valid for trip duration",
        "Correct visa fee paid",
    ]

    var body: some View {
        VStack(spacing: 0) {
            IrishNavBar(title: "Visa Refused", onBack: onBack)
            ScrollView {
                VStack(spacing: 14) {
                    // Appeal section
                    AccentCard(title: "📋  APPEAL YOUR DECISION", accentColor: .statusRed) {
                        Text("You can appeal within 2 months of your refusal date.")
                            .font(.subheadline).foregroundColor(.textSecondary)
                        if let rd = refusalDate {
                            let deadline = Calendar.current.date(byAdding: .day, value: 61, to: rd)!
                            let daysLeft = Calendar.current.dateComponents([.day], from: Date(), to: deadline).day ?? 0
                            let progress = max(0, min(1, Float(61 - daysLeft) / 61))
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(daysLeft < 0 ? "Appeal window expired" : "\(daysLeft) days left to appeal")
                                        .fontWeight(.bold)
                                        .foregroundColor(daysLeft < 14 ? .statusRed : .irishGreenDark)
                                    Text("Deadline: \(deadline.formatted(style: .long))")
                                        .font(.caption).foregroundColor(.textSecondary)
                                }
                                Spacer()
                                Button("Change") { showPicker = true }.foregroundColor(.irishGreen)
                            }
                            ProgressView(value: progress).tint(daysLeft < 14 ? .statusRed : .irishGreen)
                        } else {
                            Button("Set refusal date") { showPicker = true }
                                .foregroundColor(.statusRed).fontWeight(.semibold)
                        }
                        Button {
                            showSafari = true
                        } label: {
                            Label("Open appeals info", systemImage: "globe")
                                .fontWeight(.semibold).foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, 10)
                                .background(Color.irishGreen).clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }

                    // Reapplication timeline
                    if let rd = refusalDate {
                        let earliest = Calendar.current.date(byAdding: .day, value: 90, to: rd)!
                        let recommended = Calendar.current.date(byAdding: .day, value: 180, to: rd)!
                        let now = Date()
                        let pastEarliest = now >= earliest
                        let pastRecommended = now >= recommended
                        let elapsed = min(180, max(0, Calendar.current.dateComponents([.day], from: rd, to: now).day ?? 0))

                        AccentCard(title: "⏱️  REAPPLICATION TIMELINE", accentColor: .irishOrange) {
                            MilestoneRowView(
                                emoji: pastEarliest ? "✅" : "🔴",
                                title: "Earliest reapply (3 months)",
                                date: earliest,
                                note: pastEarliest ? "Reached — you can reapply now" : "In \(Calendar.current.dateComponents([.day], from: now, to: earliest).day ?? 0) days",
                                color: pastEarliest ? .irishGreen : .statusRed
                            )
                            Spacer().frame(height: 8)
                            MilestoneRowView(
                                emoji: pastRecommended ? "✅" : pastEarliest ? "🟡" : "🔘",
                                title: "Recommended reapply (6 months)",
                                date: recommended,
                                note: pastRecommended ? "Reached — strong position to reapply" : "In \(Calendar.current.dateComponents([.day], from: now, to: recommended).day ?? 0) days",
                                color: pastRecommended ? .irishGreen : pastEarliest ? .statusAmber : .textSecondary
                            )
                            Spacer().frame(height: 8)
                            ProgressView(value: Float(elapsed) / 180)
                                .tint(pastRecommended ? .irishGreen : pastEarliest ? .statusAmber : .statusRed)
                            HStack {
                                Text("Refusal").font(.caption2).foregroundColor(.textHint)
                                Spacer()
                                Text("3 months").font(.caption2).foregroundColor(.textHint)
                                Spacer()
                                Text("6 months").font(.caption2).foregroundColor(.textHint)
                            }
                        }
                    }

                    // Reapplication tips
                    AccentCard(title: "🔄  PLAN YOUR REAPPLICATION", accentColor: .irishOrange) {
                        ForEach([
                            ("⏳","Wait at least 3 months","Give yourself time to gather stronger evidence."),
                            ("📄","Address each refusal reason","Write a detailed cover letter responding to every reason stated."),
                            ("💰","Strengthen financial evidence","Provide 6 months of bank statements showing consistent balances."),
                            ("🏠","Show ties to home country","Evidence of employment, property, or family commitments."),
                            ("✈️","Provide a clear travel purpose","Detailed itinerary, confirmed accommodation, and invitation letters."),
                        ], id: \.1) { emoji, title, body in
                            HStack(alignment: .top, spacing: 10) {
                                Text(emoji).font(.title3)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(title).fontWeight(.semibold).foregroundColor(.irishGreenDark)
                                    Text(body).font(.caption).foregroundColor(.textSecondary)
                                }
                            }
                            .padding(.vertical, 4)
                        }

                        Divider().padding(.vertical, 4)
                        Text("PRE-APPLICATION CHECKLIST").font(.caption).fontWeight(.black).foregroundColor(.irishOrange)
                        ForEach(Array(checklist.enumerated()), id: \.offset) { idx, item in
                            HStack {
                                Image(systemName: checkedItems.contains(idx) ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(checkedItems.contains(idx) ? .irishGreen : .textSecondary)
                                Text(item).font(.subheadline)
                                    .foregroundColor(checkedItems.contains(idx) ? .irishGreen : .textSecondary)
                                    .strikethrough(checkedItems.contains(idx))
                                Spacer()
                            }
                            .onTapGesture {
                                if checkedItems.contains(idx) { checkedItems.remove(idx) } else { checkedItems.insert(idx) }
                            }
                        }
                        if checkedItems.count == checklist.count {
                            Text("✅ All items checked — ready to reapply!")
                                .font(.subheadline).fontWeight(.bold).foregroundColor(.irishGreen)
                        }
                    }
                }
                .padding(16)
            }
            .background(Color.irishGreenBg)
        }
        .sheet(isPresented: $showPicker) {
            NavigationStack {
                DatePicker("Refusal date", selection: Binding(
                    get: { refusalDate ?? Date() },
                    set: { refusalDate = $0 }
                ), in: ...Date(), displayedComponents: .date)
                .datePickerStyle(.graphical).tint(.statusRed).padding()
                .navigationTitle("Refusal date").navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { showPicker = false }.foregroundColor(.irishGreen)
                    }
                }
            }
        }
        .sheet(isPresented: $showSafari) {
            SafariView(url: URL(string: URL_APPEALS_INFO)!)
        }
    }
}

struct MilestoneRowView: View {
    let emoji: String; let title: String; let date: Date; let note: String; let color: Color
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Text(emoji).font(.title2)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).fontWeight(.semibold).foregroundColor(.irishGreenDark).font(.subheadline)
                Text(date.formatted(style: .long)).fontWeight(.heavy).foregroundColor(color)
                Text(note).font(.caption).foregroundColor(.textSecondary)
            }
        }
    }
}

struct SafariView: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> SFSafariViewController { SFSafariViewController(url: url) }
    func updateUIViewController(_ vc: SFSafariViewController, context: Context) {}
}
