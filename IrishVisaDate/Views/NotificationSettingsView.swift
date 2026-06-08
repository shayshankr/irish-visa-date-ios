import SwiftUI
import UserNotifications

struct NotificationSettingsView: View {
    @EnvironmentObject var appState: AppState
    var onBack: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            IrishNavBar(title: "Notification Settings", onBack: onBack)
            ScrollView {
                VStack(spacing: 14) {
                    AccentCard(title: "🔔  DECISION WINDOW REMINDERS", accentColor: .irishOrange) {
                        Text("Choose which reminders to receive. They are rescheduled whenever you change your tracker inputs.")
                            .font(.caption).foregroundColor(.textSecondary)
                        Spacer().frame(height: 6)
                        NotifToggleRow(title: "Window opens tomorrow",
                            subtitle: "Notified the day before your earliest expected decision date",
                            isOn: Binding(get: { appState.notificationSettings.windowOpens },
                                         set: { appState.notificationSettings.windowOpens = $0; appState.persist(); reschedule() }))
                        Divider().background(Color.dividerGreen)
                        NotifToggleRow(title: "Halfway through window",
                            subtitle: "Notified at the midpoint of your decision window",
                            isOn: Binding(get: { appState.notificationSettings.midpoint },
                                         set: { appState.notificationSettings.midpoint = $0; appState.persist(); reschedule() }))
                        Divider().background(Color.dividerGreen)
                        NotifToggleRow(title: "Application may be overdue",
                            subtitle: "Notified the day after your latest expected decision date",
                            isOn: Binding(get: { appState.notificationSettings.overdue },
                                         set: { appState.notificationSettings.overdue = $0; appState.persist(); reschedule() }))
                    }

                    AccentCard(title: "🔍  DECISIONS PAGE WATCHDOG", accentColor: .irishGreen) {
                        Text("Periodically checks the embassy's decisions page and notifies you when new decisions are published.")
                            .font(.caption).foregroundColor(.textSecondary)
                        Spacer().frame(height: 6)
                        NotifToggleRow(title: "Decisions page watchdog",
                            subtitle: "Get alerted when the embassy decisions list is updated",
                            isOn: Binding(get: { appState.notificationSettings.watchdog },
                                         set: { appState.notificationSettings.watchdog = $0; appState.persist() }))
                    }

                    AccentCard(title: "ℹ️  HOW IT WORKS", accentColor: .irishGreen) {
                        Text("Reminders are scheduled as local iOS notifications. They reset automatically when you change your embassy, VAC, date, or visa type. Deleting the app cancels all pending reminders.")
                            .font(.caption).foregroundColor(.textSecondary).lineSpacing(4)
                    }
                }
                .padding(16)
            }
            .background(Color.irishGreenBg)
        }
    }

    private func reschedule() {
        guard let win = appState.decisionWindow else { return }
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["window_opens","midpoint","overdue"])
        let s = appState.notificationSettings
        if s.windowOpens { scheduleNotif(id: "window_opens", date: Calendar.current.date(byAdding: .day, value: -1, to: win.earliest)!, title: "Window opens tomorrow", body: "Your Irish visa decision window opens tomorrow.") }
        if s.midpoint {
            let mid = win.earliest.addingTimeInterval(win.latest.timeIntervalSince(win.earliest) / 2)
            scheduleNotif(id: "midpoint", date: mid, title: "Halfway through window", body: "You are halfway through your Irish visa decision window.")
        }
        if s.overdue { scheduleNotif(id: "overdue", date: Calendar.current.date(byAdding: .day, value: 1, to: win.latest)!, title: "Application may be overdue", body: "Your Irish visa application may be overdue. Consider contacting the embassy.") }
    }

    private func scheduleNotif(id: String, date: Date, title: String, body: String) {
        guard date > Date() else { return }
        let content = UNMutableNotificationContent()
        content.title = title; content.body = body; content.sound = .default
        let comps = Calendar.current.dateComponents([.year,.month,.day,.hour,.minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }
}

struct NotifToggleRow: View {
    let title: String; let subtitle: String; @Binding var isOn: Bool
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline).fontWeight(.semibold).foregroundColor(.irishGreenDark)
                Text(subtitle).font(.caption).foregroundColor(.textSecondary)
            }
            Spacer()
            Toggle("", isOn: $isOn).tint(.irishGreen)
        }
    }
}
