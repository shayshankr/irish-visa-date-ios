import SwiftUI

struct TravelPlannerView: View {
    @EnvironmentObject var appState: AppState
    var onBack: () -> Void

    @State private var embassyId: String = "india"
    @State private var vacLabel: String = ""
    @State private var visaTypeName: String = "SHORT_STAY"
    @State private var travelDate: Date? = nil
    @State private var showDatePicker = false

    private var embassy: Embassy { ALL_EMBASSIES.first { $0.id == embassyId } ?? ALL_EMBASSIES[0] }
    private var vac: VacOption   { embassy.vacOptions.first { $0.label == vacLabel } ?? embassy.vacOptions[0] }
    private var visaType: VisaType { VisaType(rawValue: visaTypeName) ?? .shortStay }

    var body: some View {
        VStack(spacing: 0) {
            IrishNavBar(title: "Travel Date Planner", onBack: onBack)
            ScrollView {
                VStack(spacing: 14) {
                    AccentCard(title: "✈️  YOUR TRAVEL DATE", accentColor: .irishGreen) {
                        Text("Enter your planned travel date and we'll work backwards to tell you the latest safe date to submit your visa application.")
                            .font(.caption).foregroundColor(.textSecondary)
                        Button {
                            showDatePicker = true
                        } label: {
                            HStack {
                                Image(systemName: "calendar")
                                Text(travelDate.map { $0.formatted(style: .long) } ?? "Select travel date")
                                Spacer()
                                Image(systemName: "chevron.right").font(.caption)
                            }
                            .foregroundColor(travelDate == nil ? .irishGreen : .irishGreenDark)
                            .fontWeight(travelDate == nil ? .semibold : .bold)
                        }
                    }

                    AccentCard(title: "🌍  EMBASSY & VISA TYPE", accentColor: .irishGreen) {
                        Picker("Embassy", selection: $embassyId) {
                            ForEach(ALL_EMBASSIES) { emb in
                                Text("\(emb.flag) \(emb.label)").tag(emb.id)
                            }
                        }
                        .pickerStyle(.menu).tint(.irishGreen)
                        .onChange(of: embassyId) { _ in vacLabel = embassy.vacOptions[0].label }

                        Picker("VAC", selection: $vacLabel) {
                            ForEach(embassy.vacOptions) { v in Text(v.label).tag(v.label) }
                        }
                        .pickerStyle(.menu).tint(.irishGreen)

                        Picker("Visa type", selection: $visaTypeName) {
                            ForEach(VisaType.allCases) { vt in Text(vt.label).tag(vt.rawValue) }
                        }
                        .pickerStyle(.menu).tint(.irishGreen)
                    }

                    if let travel = travelDate {
                        let h = embassy.holidays
                        let needDecisionBy    = travel.subtractWorkingDays(embassy.courierDays, holidays: h)
                        let receiveForLatest  = needDecisionBy.subtractWorkingDays(visaType.maxDays, holidays: h)
                        let latestSubmit      = receiveForLatest.subtractWorkingDays(vac.transitDays, holidays: h)
                        let receiveForRecom   = needDecisionBy.subtractWorkingDays(visaType.minDays, holidays: h)
                        let recommendedSubmit = receiveForRecom.subtractWorkingDays(vac.transitDays, holidays: h)
                            .subtractWorkingDays(10, holidays: h)

                        let today = Date().utcMidnight
                        let isLatestPast = today > latestSubmit.utcMidnight
                        let isRecomClose = Calendar.current.dateComponents([.day], from: today, to: recommendedSubmit).day ?? 0 < 14

                        AccentCard(title: "📅  SUBMISSION DEADLINES", accentColor: isLatestPast ? .statusRed : .irishGreen) {
                            if isLatestPast {
                                Label("Latest safe deadline has passed — travel may not be possible", systemImage: "exclamationmark.triangle.fill")
                                    .foregroundColor(.statusRed).font(.subheadline).fontWeight(.semibold)
                            } else if isRecomClose {
                                Label("Recommended deadline is approaching — apply soon", systemImage: "clock.fill")
                                    .foregroundColor(.statusAmber).font(.subheadline).fontWeight(.semibold)
                            }

                            DeadlineRow(label: "🎯 Recommended (buffer included)", date: recommendedSubmit, color: .irishGreen)
                            Divider().background(Color.dividerGreen)
                            DeadlineRow(label: "⚠️ Latest safe (no buffer)", date: latestSubmit, color: isLatestPast ? .statusRed : .irishOrange)
                            Divider().background(Color.dividerGreen)

                            Text("Based on: \(visaType.minDays)–\(visaType.maxDays) processing days + \(vac.transitDays) VAC transit + \(embassy.courierDays) courier days")
                                .font(.caption2).foregroundColor(.textHint)
                        }

                        AccentCard(title: "⚖️  ALL VAC OPTIONS COMPARED", accentColor: .irishGreen) {
                            ForEach(embassy.vacOptions) { opt in
                                let rfl   = needDecisionBy.subtractWorkingDays(visaType.maxDays, holidays: h)
                                let ls    = rfl.subtractWorkingDays(opt.transitDays, holidays: h)
                                let isPast = today > ls.utcMidnight
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(opt.label).fontWeight(.semibold).foregroundColor(.irishGreenDark)
                                        Text("Latest: \(ls.formatted(style: .medium))").font(.caption).foregroundColor(isPast ? .statusRed : .textSecondary)
                                    }
                                    Spacer()
                                    Image(systemName: isPast ? "xmark.circle.fill" : "checkmark.circle.fill")
                                        .foregroundColor(isPast ? .statusRed : .irishGreen)
                                }
                                .padding(.vertical, 4)
                                if opt.label != embassy.vacOptions.last?.label { Divider().background(Color.dividerGreen) }
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(Color.irishGreenBg)
        }
        .onAppear { embassyId = appState.embassyId; vacLabel = appState.vacLabel; visaTypeName = appState.visaTypeName }
        .sheet(isPresented: $showDatePicker) {
            NavigationStack {
                DatePicker("Travel date", selection: Binding(get: { travelDate ?? Date() }, set: { travelDate = $0 }),
                           in: Date()..., displayedComponents: .date)
                    .datePickerStyle(.graphical).tint(.irishGreen).padding()
                    .navigationTitle("Travel date").navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Done") { showDatePicker = false }.foregroundColor(.irishGreen)
                        }
                    }
            }
        }
    }
}

struct DeadlineRow: View {
    let label: String; let date: Date; let color: Color
    var body: some View {
        HStack {
            Text(label).font(.subheadline).foregroundColor(.irishGreenDark)
            Spacer()
            Text(date.formatted(style: .medium)).fontWeight(.bold).foregroundColor(color)
        }
        .padding(.vertical, 4)
    }
}
