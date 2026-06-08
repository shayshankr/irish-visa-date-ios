import SwiftUI

private let DOC_CATEGORIES = [
    "Police Clearance","Bank Statement","Employment Letter","Insurance Policy",
    "Invitation Letter","Medical Certificate","Travel Insurance","Other",
]

struct DocumentTrackerView: View {
    @EnvironmentObject var appState: AppState
    var onBack: () -> Void

    @State private var showAdd = false
    @State private var newName = ""
    @State private var newCategory = DOC_CATEGORIES[0]
    @State private var newExpiry = Date()

    private var today: Date { Date().utcMidnight }
    private var red:   [TrackedDocument] { appState.trackedDocuments.filter { expiryDays($0) < 0 } }
    private var amber: [TrackedDocument] { appState.trackedDocuments.filter { let d = expiryDays($0); return d >= 0 && d < 90 } }
    private var green: [TrackedDocument] { appState.trackedDocuments.filter { expiryDays($0) >= 90 } }

    private func expiryDays(_ doc: TrackedDocument) -> Int {
        guard let exp = parseDateISO(doc.expiryDate) else { return -999 }
        return Calendar.current.dateComponents([.day], from: today, to: exp.utcMidnight).day ?? 0
    }

    var body: some View {
        VStack(spacing: 0) {
            IrishNavBar(title: "Document Expiry Tracker", onBack: onBack)
            ScrollView {
                VStack(spacing: 14) {
                    Button { showAdd = true } label: {
                        Label("Add document", systemImage: "plus.circle.fill")
                            .fontWeight(.bold).foregroundColor(.white).frame(maxWidth: .infinity).padding()
                            .background(Color.irishGreen).clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.horizontal, 16).padding(.top, 16)

                    if !red.isEmpty { DocSection(title: "🔴 Expired", docs: red, onDelete: { appState.deleteDocument(id: $0) }, daysFor: expiryDays) }
                    if !amber.isEmpty { DocSection(title: "🟡 Expiring soon (< 90 days)", docs: amber, onDelete: { appState.deleteDocument(id: $0) }, daysFor: expiryDays) }
                    if !green.isEmpty { DocSection(title: "🟢 Valid (90+ days)", docs: green, onDelete: { appState.deleteDocument(id: $0) }, daysFor: expiryDays) }

                    if appState.trackedDocuments.isEmpty {
                        AccentCard(title: "📄  NO DOCUMENTS", accentColor: .irishOrange) {
                            Text("Tap \"Add document\" to start tracking expiry dates for your police certificates, bank statements, and other application documents.")
                                .font(.caption).foregroundColor(.textSecondary)
                        }
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.bottom, 20)
            }
            .background(Color.irishGreenBg)
        }
        .sheet(isPresented: $showAdd) {
            NavigationStack {
                Form {
                    Section("Document details") {
                        TextField("Document name", text: $newName)
                        Picker("Category", selection: $newCategory) {
                            ForEach(DOC_CATEGORIES, id: \.self) { Text($0) }
                        }
                        DatePicker("Expiry date", selection: $newExpiry, displayedComponents: .date)
                            .tint(.irishGreen)
                    }
                }
                .navigationTitle("Add Document").navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Add") {
                            guard !newName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                            let doc = TrackedDocument(name: newName, category: newCategory, expiryDate: newExpiry.isoString())
                            appState.saveDocument(doc)
                            newName = ""; showAdd = false
                        }
                        .foregroundColor(.irishGreen)
                    }
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showAdd = false } }
                }
            }
        }
    }
}

struct DocSection: View {
    let title: String
    let docs: [TrackedDocument]
    var onDelete: (String) -> Void
    var daysFor: (TrackedDocument) -> Int

    var body: some View {
        AccentCard(title: title, accentColor: .irishGreen) {
            ForEach(docs) { doc in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(doc.name).fontWeight(.semibold).foregroundColor(.irishGreenDark)
                        Text(doc.category).font(.caption).foregroundColor(.textSecondary)
                        Text("Expiry: \(doc.expiryDate)").font(.caption2).foregroundColor(.textHint)
                    }
                    Spacer()
                    let d = daysFor(doc)
                    Text(d < 0 ? "Expired" : "\(d)d left")
                        .font(.caption).fontWeight(.bold)
                        .foregroundColor(d < 0 ? .statusRed : d < 90 ? .statusAmber : .irishGreen)
                    Button { onDelete(doc.id) } label: {
                        Image(systemName: "trash").foregroundColor(.statusRed).padding(.leading, 8)
                    }
                }
                .padding(.vertical, 4)
                if doc.id != docs.last?.id { Divider().background(Color.dividerGreen) }
            }
        }
        .padding(.horizontal, 16)
    }
}
