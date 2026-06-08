import SwiftUI

struct ApplicationListView: View {
    @EnvironmentObject var appState: AppState
    var onBack: () -> Void
    var onLoad: (SavedApplication) -> Void

    var body: some View {
        VStack(spacing: 0) {
            IrishNavBar(title: "My Applications", onBack: onBack)
            if appState.savedApplications.isEmpty {
                Spacer()
                VStack(spacing: 12) {
                    Text("📁").font(.system(size: 48))
                    Text("No saved applications yet").fontWeight(.semibold).foregroundColor(.irishGreenDark)
                    Text("Use the 💾 button on the tracker to save your current application.")
                        .font(.caption).foregroundColor(.textSecondary).multilineTextAlignment(.center)
                }
                .padding(32)
                Spacer()
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(appState.savedApplications) { app in
                            AppCard(app: app, onLoad: { onLoad(app) },
                                    onDelete: { appState.deleteApplication(id: app.id) },
                                    onSaveNotes: { notes in appState.updateApplicationNotes(id: app.id, notes: notes) },
                                    onSetDecisionDate: { date in appState.setApplicationDecisionDate(id: app.id, date: date) })
                        }
                    }
                    .padding(16)
                }
                .background(Color.irishGreenBg)
            }
        }
    }
}

struct AppCard: View {
    let app: SavedApplication
    var onLoad: () -> Void
    var onDelete: () -> Void
    var onSaveNotes: (String) -> Void
    var onSetDecisionDate: (String) -> Void

    @State private var showNotes = false
    @State private var editNotes: String = ""
    @State private var showDecisionPicker = false
    @State private var decisionDate = Date()

    private var statusColor: Color {
        switch app.status {
        case "GRANTED": return .irishGreen
        case "REFUSED": return .statusRed
        default: return .irishOrange
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) {
                Rectangle().fill(statusColor).frame(width: 4)
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(app.embassyFlag).font(.title2)
                        Text(app.embassyLabel).fontWeight(.bold).foregroundColor(.irishGreenDark)
                        Spacer()
                        Button(action: onDelete) { Image(systemName: "trash").foregroundColor(.statusRed) }
                    }
                    Text("\(app.visaTypeLabel)  •  \(app.vacLabel)")
                        .font(.caption).foregroundColor(.textSecondary)
                    Text("Submitted \(app.submissionDate)")
                        .font(.caption).foregroundColor(.textHint)

                    if !app.notes.isEmpty {
                        HStack(alignment: .top, spacing: 4) {
                            Text("📝").font(.caption)
                            Text(app.notes).font(.caption).foregroundColor(.textSecondary)
                        }
                    }

                    HStack {
                        Button(action: onLoad) {
                            Text("Load into tracker").font(.caption).fontWeight(.semibold).foregroundColor(.irishGreen)
                        }
                        Spacer()
                        Button { editNotes = app.notes; showNotes = true } label: {
                            Image(systemName: "pencil").foregroundColor(.irishGreen)
                        }
                        Button { showDecisionPicker = true } label: {
                            Text(app.decisionDate.isEmpty ? "+ Date" : app.decisionDate)
                                .font(.caption).foregroundColor(.irishOrange)
                        }
                    }
                }
                .padding(12)
            }
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
        .alert("Application Notes", isPresented: $showNotes) {
            TextField("Your notes", text: $editNotes)
            Button("Save") { onSaveNotes(editNotes) }
            Button("Cancel", role: .cancel) {}
        }
        .sheet(isPresented: $showDecisionPicker) {
            NavigationStack {
                DatePicker("Decision date", selection: $decisionDate, in: ...Date(), displayedComponents: .date)
                    .datePickerStyle(.graphical).tint(.irishGreen).padding()
                    .navigationTitle("Decision date").navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Save") { onSetDecisionDate(decisionDate.isoString()); showDecisionPicker = false }
                                .foregroundColor(.irishGreen)
                        }
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel") { showDecisionPicker = false }
                        }
                    }
            }
        }
    }
}
