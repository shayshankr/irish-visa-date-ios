import SwiftUI

private struct ProcessingRecord: Identifiable {
    let id: String
    let embassyFlag: String
    let embassyLabel: String
    let visaTypeLabel: String
    let submissionDate: Date
    let decisionDate: Date
    let status: String
    var days: Int { submissionDate.workingDaysBetween(to: decisionDate, holidays: ALL_HOLIDAYS) }
}

private struct GroupStats: Identifiable {
    let id: String
    let title: String
    let records: [ProcessingRecord]
    var count: Int { records.count }
    var avgDays: Int { count == 0 ? 0 : records.map(\.days).reduce(0, +) / count }
    var minDays: Int { records.map(\.days).min() ?? 0 }
    var maxDays: Int { records.map(\.days).max() ?? 0 }
    var granted: Int { records.filter { $0.status == "GRANTED" }.count }
    var refused: Int { records.filter { $0.status == "REFUSED" }.count }
}

struct CommunityTimesView: View {
    @EnvironmentObject var appState: AppState
    var onBack: () -> Void

    private var groups: [GroupStats] {
        let records: [ProcessingRecord] = appState.savedApplications.compactMap { app in
            guard !app.decisionDate.isEmpty,
                  let sub = parseDateISO(app.submissionDate),
                  let dec = parseDateISO(app.decisionDate) else { return nil }
            return ProcessingRecord(id: app.id, embassyFlag: app.embassyFlag, embassyLabel: app.embassyLabel,
                                    visaTypeLabel: app.visaTypeLabel, submissionDate: sub,
                                    decisionDate: dec, status: app.status)
        }
        var dict: [String: [ProcessingRecord]] = [:]
        for r in records {
            let key = "\(r.embassyFlag) \(r.embassyLabel) — \(r.visaTypeLabel)"
            dict[key, default: []].append(r)
        }
        return dict.map { GroupStats(id: $0.key, title: $0.key, records: $0.value) }
            .sorted { $0.count > $1.count }
    }

    var body: some View {
        VStack(spacing: 0) {
            IrishNavBar(title: "Community Processing Times", onBack: onBack)
            ScrollView {
                VStack(spacing: 14) {
                    AccentCard(title: "ℹ️  HOW THIS WORKS", accentColor: .irishGreen) {
                        Text("This screen aggregates real processing times from your own saved applications. Add a decision date to any saved application to contribute to the stats.")
                            .font(.caption).foregroundColor(.textSecondary)
                    }

                    if groups.isEmpty {
                        AccentCard(title: "📊  NO DATA YET", accentColor: .irishOrange) {
                            VStack(spacing: 8) {
                                Text("No completed applications yet.")
                                    .fontWeight(.semibold).foregroundColor(.irishGreenDark)
                                Text("Go to My Applications and add a decision date to your saved applications.")
                                    .font(.caption).foregroundColor(.textSecondary)
                            }
                        }
                    } else {
                        ForEach(groups) { group in
                            AccentCard(title: group.title, accentColor: .irishGreen) {
                                HStack(spacing: 16) {
                                    StatBox(label: "Avg", value: "\(group.avgDays)d", color: .irishGreen)
                                    StatBox(label: "Min", value: "\(group.minDays)d", color: .irishGreenLight)
                                    StatBox(label: "Max", value: "\(group.maxDays)d", color: .irishOrange)
                                    StatBox(label: "Count", value: "\(group.count)", color: .irishGreenDark)
                                }
                                Divider().background(Color.dividerGreen)
                                HStack {
                                    Label("\(group.granted) granted", systemImage: "checkmark.circle.fill").foregroundColor(.irishGreen).font(.caption)
                                    Spacer()
                                    Label("\(group.refused) refused", systemImage: "xmark.circle.fill").foregroundColor(.statusRed).font(.caption)
                                }
                                ForEach(group.records) { r in
                                    HStack {
                                        Text(r.submissionDate.formatted(style: .medium)).font(.caption2).foregroundColor(.textHint)
                                        Spacer()
                                        Text("\(r.days) days").font(.caption).fontWeight(.semibold)
                                            .foregroundColor(r.status == "GRANTED" ? .irishGreen : .statusRed)
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(Color.irishGreenBg)
        }
    }
}

struct StatBox: View {
    let label: String; let value: String; let color: Color
    var body: some View {
        VStack(spacing: 2) {
            Text(value).font(.title3).fontWeight(.black).foregroundColor(color)
            Text(label).font(.caption2).foregroundColor(.textHint)
        }
        .frame(maxWidth: .infinity)
        .padding(8).background(color.opacity(0.08)).clipShape(RoundedRectangle(cornerRadius: 8))
    }
}
