import SwiftUI

struct VisaTrackerView: View {
    @EnvironmentObject var appState: AppState
    var onNavigate: (AppScreen) -> Void
    var onOpenChecklist: (VisaType) -> Void
    var onOpenDecisions: (String) -> Void

    @State private var showDatePicker = false
    @State private var showStatusSheet = false
    @State private var showCompareVac = false
    @State private var showShareSheet = false
    @State private var shareText = ""

    private var embassy: Embassy { appState.selectedEmbassy }
    private var vac: VacOption   { appState.selectedVac }
    private var visaType: VisaType { appState.selectedVisaType }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            ZStack {
                Color.darkHeader.ignoresSafeArea(edges: .top)
                HStack {
                    Text("🇮🇪").font(.title2)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Irish Visa").font(.headline).fontWeight(.black).foregroundColor(.white)
                        Text("Expected Date").font(.caption).foregroundColor(.irishGreenLight)
                    }
                    Spacer()
                    Button { saveApplication() } label: {
                        Text("💾").font(.title3)
                            .padding(8).background(Color.irishGreen.opacity(0.3)).clipShape(Circle())
                    }
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
            .frame(height: 56)

            ScrollView {
                VStack(spacing: 14) {
                    // Embassy
                    AccentCard(title: "🌍  IRISH EMBASSY", accentColor: .irishGreen) {
                        Picker("Embassy", selection: $appState.embassyId) {
                            ForEach(ALL_EMBASSIES) { emb in
                                Text("\(emb.flag) \(emb.label)").tag(emb.id)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(.irishGreen)
                        .onChange(of: appState.embassyId) { _ in
                            appState.vacLabel = appState.selectedEmbassy.vacOptions[0].label
                            appState.persist()
                        }

                        if !embassy.vacBookingUrl.isEmpty {
                            Link(destination: URL(string: embassy.vacBookingUrl)!) {
                                Label("Book VAC appointment", systemImage: "globe")
                                    .font(.caption).foregroundColor(.irishGreen)
                            }
                        }
                    }

                    // VAC
                    AccentCard(title: "📍  VAC LOCATION", accentColor: .irishGreen) {
                        ForEach(embassy.vacOptions) { opt in
                            Button {
                                appState.vacLabel = opt.label
                                appState.persist()
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: appState.vacLabel == opt.label ? "largecircle.fill.circle" : "circle")
                                        .foregroundColor(.irishGreen)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(opt.label).fontWeight(.semibold).foregroundColor(.irishGreenDark)
                                        Text("\(opt.cities) · \(opt.transitDays) transit day\(opt.transitDays == 1 ? "" : "s")")
                                            .font(.caption).foregroundColor(.textSecondary)
                                    }
                                    Spacer()
                                }
                            }
                            if opt.label != embassy.vacOptions.last?.label {
                                Divider().background(Color.dividerGreen)
                            }
                        }
                    }

                    // Submission date
                    AccentCard(title: "📅  APPLICATION SUBMITTED", accentColor: .irishGreen) {
                        if let sub = appState.submissionDate {
                            HStack {
                                Text(sub.formatted(style: .long))
                                    .fontWeight(.semibold).foregroundColor(.irishGreenDark)
                                Spacer()
                                Button("Change") { showDatePicker = true }
                                    .font(.subheadline).foregroundColor(.irishGreen)
                            }
                        } else {
                            Button {
                                showDatePicker = true
                            } label: {
                                Label("Pick submission date", systemImage: "calendar")
                                    .foregroundColor(.irishGreen).fontWeight(.semibold)
                            }
                        }
                    }
                    .sheet(isPresented: $showDatePicker) {
                        DatePickerSheet(date: Binding(
                            get: { appState.submissionDate ?? Date() },
                            set: { appState.submissionDate = $0; appState.persist() }
                        ), onDone: { showDatePicker = false })
                    }

                    // Visa type
                    AccentCard(title: "🛂  VISA TYPE", accentColor: .irishGreen) {
                        Picker("Visa type", selection: $appState.visaTypeName) {
                            ForEach(VisaType.allCases) { vt in
                                Text(vt.label).tag(vt.rawValue)
                            }
                        }
                        .pickerStyle(.menu).tint(.irishGreen)
                        .onChange(of: appState.visaTypeName) { _ in appState.persist() }

                        Text("Fee: €\(visaType.feeEur) · \(visaType.minDays)–\(visaType.maxDays) working days")
                            .font(.caption).foregroundColor(.textSecondary)
                    }

                    // Decision window
                    if let win = appState.decisionWindow {
                        let today = Date().utcMidnight
                        let isOverdue  = today > win.latest.utcMidnight
                        let isInWindow = today >= win.earliest.utcMidnight && !isOverdue
                        let accentColor: Color = isOverdue ? .statusRed : isInWindow ? .irishOrange : .irishGreen

                        AccentCard(title: "🗓  EXPECTED DECISION WINDOW", accentColor: accentColor) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Earliest").font(.caption).foregroundColor(.textHint)
                                    Text(win.earliest.formatted(style: .medium))
                                        .fontWeight(.bold).foregroundColor(.irishGreenDark)
                                }
                                Spacer()
                                Text("→").foregroundColor(.textSecondary)
                                Spacer()
                                VStack(alignment: .trailing, spacing: 4) {
                                    Text("Latest").font(.caption).foregroundColor(.textHint)
                                    Text(win.latest.formatted(style: .medium))
                                        .fontWeight(.bold).foregroundColor(isOverdue ? .statusRed : .irishGreenDark)
                                }
                            }

                            Divider().background(Color.dividerGreen)

                            let daysUntil = today.workingDaysBetween(to: win.earliest, holidays: embassy.holidays)
                            let daysLeft  = today.workingDaysBetween(to: win.latest, holidays: embassy.holidays)
                            Group {
                                if isOverdue {
                                    Label("Application may be overdue — contact the visa office", systemImage: "exclamationmark.triangle.fill")
                                        .font(.caption).foregroundColor(.statusRed)
                                } else if isInWindow {
                                    Text("⏳ Decision window open — \(daysLeft) working days remaining")
                                        .font(.caption).foregroundColor(.irishOrange).fontWeight(.semibold)
                                } else {
                                    Text("⏰ Window opens in \(daysUntil) working days")
                                        .font(.caption).foregroundColor(.irishGreen).fontWeight(.semibold)
                                }
                            }

                            Text(embassy.courierNote)
                                .font(.caption2).foregroundColor(.textHint)

                            Button { onOpenDecisions(embassy.decisionsUrl) } label: {
                                Label("Open visa decisions page", systemImage: "globe")
                                    .font(.subheadline).fontWeight(.semibold)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity).padding(.vertical, 10)
                                    .background(Color.irishGreen)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }

                    // Status buttons
                    AccentCard(title: "🔔  GOT AN UPDATE?", accentColor: .irishOrange) {
                        VStack(spacing: 10) {
                            Button { onNavigate(.granted); updateStatus("GRANTED") } label: {
                                Label("I got my visa!", systemImage: "checkmark.circle.fill")
                                    .frame(maxWidth: .infinity).padding().fontWeight(.bold)
                                    .background(Color.irishGreen).foregroundColor(.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            Button { onNavigate(.refused); updateStatus("REFUSED") } label: {
                                Label("My visa was refused", systemImage: "xmark.circle.fill")
                                    .frame(maxWidth: .infinity).padding().fontWeight(.bold)
                                    .background(Color.statusRed).foregroundColor(.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            Button { showStatusSheet = true } label: {
                                Label("No decision yet", systemImage: "clock.fill")
                                    .frame(maxWidth: .infinity).padding().fontWeight(.bold)
                                    .background(Color.irishOrange).foregroundColor(.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }

                    // Quick actions
                    AccentCard(title: "⚡  QUICK ACTIONS", accentColor: .irishGreen) {
                        let actions: [(String, String, () -> Void)] = [
                            ("🗓", "Travel Plan",  { onNavigate(.travelPlanner) }),
                            ("📋", "Validity",     { onNavigate(.visaValidity) }),
                            ("💰", "Costs",        { onNavigate(.costCalculator) }),
                            ("📄", "Docs",         { onNavigate(.docTracker) }),
                            ("📊", "Times",        { onNavigate(.communityTimes) }),
                            ("⚖️", "Compare",      { showCompareVac = true }),
                            ("📁", "My Apps",      { onNavigate(.appList) }),
                            ("❓", "FAQ",          { onNavigate(.faq) }),
                            ("🔔", "Notifs",       { onNavigate(.notificationSettings) }),
                            ("📋", "Checklist",    { onOpenChecklist(visaType) }),
                            ("📤", "Share",        { shareWindow() }),
                        ]
                        let cols = Array(repeating: GridItem(.flexible(), spacing: 8), count: 4)
                        LazyVGrid(columns: cols, spacing: 8) {
                            ForEach(actions, id: \.1) { icon, label, action in
                                QuickActionButton(icon: icon, label: label, action: action)
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(Color.irishGreenBg)
        }
        .sheet(isPresented: $showStatusSheet) {
            NoDecisionSheet(embassy: embassy, onDismiss: { showStatusSheet = false })
        }
        .sheet(isPresented: $showCompareVac) {
            CompareVacSheet(embassy: embassy, submissionDate: appState.submissionDate, visaType: visaType, onDismiss: { showCompareVac = false })
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(activityItems: [shareText])
        }
    }

    private func updateStatus(_ status: String) {
        let entry = "\(status) on \(Date().formatted(style: .medium))"
        let history = appState.statusHistory.isEmpty ? entry : "\(appState.statusHistory)|\(entry)"
        appState.applicationStatus = status
        appState.statusHistory = history
        appState.persist()
    }

    private func saveApplication() {
        appState.saveCurrentApplication()
    }

    private func shareWindow() {
        guard let win = appState.decisionWindow else { return }
        shareText = "🇮🇪 Irish Visa — \(embassy.flag) \(embassy.label)\nEarliest: \(win.earliest.formatted(style: .medium))\nLatest: \(win.latest.formatted(style: .medium))\nVia Irish Visa Expected Date app"
        showShareSheet = true
    }
}

struct DatePickerSheet: View {
    @Binding var date: Date
    var onDone: () -> Void

    var body: some View {
        NavigationStack {
            DatePicker("Submission date", selection: $date, in: ...Date(), displayedComponents: .date)
                .datePickerStyle(.graphical).tint(.irishGreen).padding()
                .navigationTitle("Pick date").navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done", action: onDone).foregroundColor(.irishGreen)
                    }
                }
        }
    }
}

struct NoDecisionSheet: View {
    let embassy: Embassy
    var onDismiss: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("If your application seems delayed, you can contact the embassy directly.")
                        .font(.subheadline).foregroundColor(.textSecondary)

                    Link(destination: URL(string: "mailto:\(embassy.contact.email)")!) {
                        Label(embassy.contact.email, systemImage: "envelope.fill")
                            .foregroundColor(.white).frame(maxWidth: .infinity).padding()
                            .background(Color.irishGreen).clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    Text(embassy.contact.address).font(.caption).foregroundColor(.textSecondary)
                }
                .padding(20)
            }
            .navigationTitle("Contact Embassy").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", action: onDismiss)
                }
            }
        }
    }
}

struct CompareVacSheet: View {
    let embassy: Embassy
    let submissionDate: Date?
    let visaType: VisaType
    var onDismiss: () -> Void

    var body: some View {
        NavigationStack {
            List(embassy.vacOptions) { vac in
                if let sub = submissionDate {
                    let h = embassy.holidays
                    let receive  = sub.addWorkingDays(vac.transitDays, holidays: h)
                    let earliest = receive.addWorkingDays(visaType.minDays, holidays: h)
                    let latest   = receive.addWorkingDays(visaType.maxDays, holidays: h)
                    let isPast   = Date().utcMidnight > latest.utcMidnight
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(vac.label).fontWeight(.bold).foregroundColor(.irishGreenDark)
                            Spacer()
                            if isPast {
                                Text("Overdue").font(.caption).foregroundColor(.statusRed)
                            } else {
                                Image(systemName: "checkmark.circle.fill").foregroundColor(.irishGreen)
                            }
                        }
                        Text("\(earliest.formatted(style: .medium)) – \(latest.formatted(style: .medium))")
                            .font(.caption).foregroundColor(.textSecondary)
                        Text(vac.cities).font(.caption2).foregroundColor(.textHint)
                    }
                    .padding(.vertical, 4)
                } else {
                    Text(vac.label).foregroundColor(.textSecondary)
                }
            }
            .navigationTitle("Compare VAC Options").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", action: onDismiss)
                }
            }
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
