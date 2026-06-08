import SwiftUI

struct VisaValidityView: View {
    var onBack: () -> Void

    @State private var grantDate: Date = Date()
    @State private var validFromDate: Date = Date()
    @State private var durationDays: String = "90"
    @State private var entryType: String = "Single"
    @State private var actualEntry: Date? = nil
    @State private var hasEntered: Bool = false
    @State private var showEntryPicker = false

    private let entryTypes = ["Single", "Double", "Multiple"]

    private var validFrom: Date { validFromDate.utcMidnight }
    private var duration: Int { Int(durationDays) ?? 90 }
    private var latestEntry: Date { Calendar(identifier: .gregorian).date(byAdding: .day, value: duration - 1, to: validFrom)! }
    private var mustLeaveBy: Date? {
        guard let entry = actualEntry else { return nil }
        return Calendar(identifier: .gregorian).date(byAdding: .day, value: duration - 1, to: entry.utcMidnight)
    }
    private var daysUsed: Int? {
        guard let entry = actualEntry else { return nil }
        return Calendar.current.dateComponents([.day], from: entry.utcMidnight, to: Date().utcMidnight).day ?? 0
    }
    private var daysRemaining: Int? {
        guard let leave = mustLeaveBy else { return nil }
        return Calendar.current.dateComponents([.day], from: Date().utcMidnight, to: leave).day ?? 0
    }

    var body: some View {
        VStack(spacing: 0) {
            IrishNavBar(title: "Visa Validity Calculator", onBack: onBack)
            ScrollView {
                VStack(spacing: 14) {
                    AccentCard(title: "🗂  VISA STICKER DETAILS", accentColor: .irishGreen) {
                        DatePickerRow(label: "Grant date", date: $grantDate)
                        Divider().background(Color.dividerGreen)
                        DatePickerRow(label: "Valid from", date: $validFromDate)
                        Divider().background(Color.dividerGreen)
                        HStack {
                            Text("Duration (days)").font(.subheadline).foregroundColor(.irishGreenDark)
                            Spacer()
                            TextField("90", text: $durationDays)
                                .keyboardType(.numberPad).multilineTextAlignment(.trailing)
                                .frame(width: 60).fontWeight(.bold)
                        }
                        Divider().background(Color.dividerGreen)
                        HStack {
                            Text("Entry type").font(.subheadline).foregroundColor(.irishGreenDark)
                            Spacer()
                            Picker("", selection: $entryType) {
                                ForEach(entryTypes, id: \.self) { Text($0) }
                            }
                            .pickerStyle(.menu).tint(.irishGreen)
                        }
                    }

                    AccentCard(title: "📊  VALIDITY SUMMARY", accentColor: .irishGreen) {
                        InfoRow(label: "Valid from",       value: validFrom.formatted(style: .medium))
                        InfoRow(label: "Latest entry by",  value: latestEntry.formatted(style: .medium), valueColor: .irishOrange)
                        InfoRow(label: "Duration",         value: "\(duration) days")
                        InfoRow(label: "Entry type",       value: entryType)
                    }

                    AccentCard(title: "✈️  ACTUAL ENTRY (OPTIONAL)", accentColor: .irishGreen) {
                        Toggle("I have entered Ireland", isOn: $hasEntered).tint(.irishGreen)
                        if hasEntered {
                            DatePickerRow(label: "Entry date", date: Binding(
                                get: { actualEntry ?? Date() },
                                set: { actualEntry = $0 }
                            ))
                            if let rem = daysRemaining, let used = daysUsed, let leave = mustLeaveBy {
                                Divider().background(Color.dividerGreen)
                                InfoRow(label: "Days used", value: "\(used)")
                                InfoRow(label: "Days remaining", value: "\(rem)", valueColor: rem < 14 ? .statusRed : .irishGreen)
                                InfoRow(label: "Must leave by", value: leave.formatted(style: .long), valueColor: rem < 0 ? .statusRed : .irishGreenDark)

                                let progress = Float(used) / Float(duration)
                                ProgressView(value: max(0, min(1, progress)))
                                    .tint(rem < 0 ? .statusRed : rem < 14 ? .statusAmber : .irishGreen)

                                if rem < 0 {
                                    Label("Overstay detected — leave immediately", systemImage: "exclamationmark.octagon.fill")
                                        .font(.caption).foregroundColor(.statusRed).fontWeight(.bold)
                                }
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(Color.irishGreenBg)
        }
        .onChange(of: hasEntered) { on in if !on { actualEntry = nil } else { actualEntry = Date() } }
    }
}

struct InfoRow: View {
    let label: String; let value: String; var valueColor: Color = .irishGreenDark
    var body: some View {
        HStack {
            Text(label).font(.subheadline).foregroundColor(.textSecondary)
            Spacer()
            Text(value).fontWeight(.semibold).foregroundColor(valueColor)
        }
        .padding(.vertical, 3)
    }
}

struct DatePickerRow: View {
    let label: String; @Binding var date: Date
    var body: some View {
        DatePicker(label, selection: $date, displayedComponents: .date)
            .font(.subheadline).tint(.irishGreen)
    }
}
