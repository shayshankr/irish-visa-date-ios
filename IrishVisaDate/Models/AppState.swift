import Foundation
import Combine

struct SavedApplication: Identifiable, Codable {
    var id: String = UUID().uuidString
    var embassyId: String
    var embassyFlag: String
    var embassyLabel: String
    var vacLabel: String
    var submissionDate: String
    var visaTypeName: String
    var visaTypeLabel: String
    var status: String = "PENDING"
    var statusHistory: String = ""
    var notes: String = ""
    var decisionDate: String = ""
}

struct TrackedDocument: Identifiable, Codable {
    var id: String = UUID().uuidString
    var name: String
    var category: String
    var expiryDate: String
    var reminderDays: Int = 30
}

struct IVNotificationSettings: Codable {
    var windowOpens: Bool = true
    var midpoint: Bool = false
    var overdue: Bool = true
    var watchdog: Bool = false
}

class AppState: ObservableObject {
    static let shared = AppState()

    // ── Tracker inputs ──────────────────────────────────────────────────────
    @Published var embassyId: String = "india"
    @Published var vacLabel: String = ""
    @Published var submissionDate: Date? = nil
    @Published var visaTypeName: String = "SHORT_STAY"

    // ── Application status ──────────────────────────────────────────────────
    @Published var applicationStatus: String = "PENDING"
    @Published var statusHistory: String = ""

    // ── Lists & settings ────────────────────────────────────────────────────
    @Published var savedApplications: [SavedApplication] = []
    @Published var trackedDocuments: [TrackedDocument] = []
    @Published var notificationSettings: IVNotificationSettings = IVNotificationSettings()
    @Published var onboardingDone: Bool = false

    private let ud = UserDefaults.standard

    init() { load() }

    // MARK: - Derived
    var selectedEmbassy: Embassy {
        ALL_EMBASSIES.first { $0.id == embassyId } ?? ALL_EMBASSIES[0]
    }
    var selectedVac: VacOption {
        selectedEmbassy.vacOptions.first { $0.label == vacLabel }
            ?? selectedEmbassy.vacOptions[0]
    }
    var selectedVisaType: VisaType {
        VisaType(rawValue: visaTypeName) ?? .shortStay
    }
    var decisionWindow: (receive: Date, earliest: Date, latest: Date)? {
        guard let sub = submissionDate else { return nil }
        let h = selectedEmbassy.holidays
        let receive   = sub.addWorkingDays(selectedVac.transitDays, holidays: h)
        let earliest  = receive.addWorkingDays(selectedVisaType.minDays, holidays: h)
        let latest    = receive.addWorkingDays(selectedVisaType.maxDays, holidays: h)
        return (receive, earliest, latest)
    }

    // MARK: - Persistence
    func load() {
        embassyId         = ud.string(forKey: "embassyId") ?? "india"
        vacLabel          = ud.string(forKey: "vacLabel") ?? ""
        visaTypeName      = ud.string(forKey: "visaTypeName") ?? "SHORT_STAY"
        applicationStatus = ud.string(forKey: "applicationStatus") ?? "PENDING"
        statusHistory     = ud.string(forKey: "statusHistory") ?? ""
        onboardingDone    = ud.bool(forKey: "onboardingDone")
        if let ts = ud.object(forKey: "submissionDate") as? Double, ts > 0 {
            submissionDate = Date(timeIntervalSince1970: ts)
        }
        if let data = ud.data(forKey: "savedApplications"),
           let apps = try? JSONDecoder().decode([SavedApplication].self, from: data) {
            savedApplications = apps
        }
        if let data = ud.data(forKey: "trackedDocuments"),
           let docs = try? JSONDecoder().decode([TrackedDocument].self, from: data) {
            trackedDocuments = docs
        }
        if let data = ud.data(forKey: "notifSettings"),
           let s = try? JSONDecoder().decode(IVNotificationSettings.self, from: data) {
            notificationSettings = s
        }
    }

    func persist() {
        ud.set(embassyId, forKey: "embassyId")
        ud.set(vacLabel,  forKey: "vacLabel")
        ud.set(visaTypeName, forKey: "visaTypeName")
        ud.set(applicationStatus, forKey: "applicationStatus")
        ud.set(statusHistory, forKey: "statusHistory")
        ud.set(submissionDate?.timeIntervalSince1970 ?? 0, forKey: "submissionDate")
        if let d = try? JSONEncoder().encode(savedApplications) { ud.set(d, forKey: "savedApplications") }
        if let d = try? JSONEncoder().encode(trackedDocuments) { ud.set(d, forKey: "trackedDocuments") }
        if let d = try? JSONEncoder().encode(notificationSettings) { ud.set(d, forKey: "notifSettings") }
    }

    func markOnboardingDone() {
        onboardingDone = true
        ud.set(true, forKey: "onboardingDone")
    }

    // MARK: - Application helpers
    func saveCurrentApplication() {
        guard let sub = submissionDate else { return }
        let emb = selectedEmbassy
        let vt  = selectedVisaType
        let app = SavedApplication(
            embassyId: embassyId, embassyFlag: emb.flag, embassyLabel: emb.label,
            vacLabel: vacLabel, submissionDate: sub.isoString(),
            visaTypeName: visaTypeName, visaTypeLabel: vt.label,
            status: applicationStatus, statusHistory: statusHistory
        )
        savedApplications.append(app)
        persist()
    }

    func deleteApplication(id: String) {
        savedApplications.removeAll { $0.id == id }
        persist()
    }

    func updateApplicationNotes(id: String, notes: String) {
        if let i = savedApplications.firstIndex(where: { $0.id == id }) {
            savedApplications[i].notes = notes
            persist()
        }
    }

    func setApplicationDecisionDate(id: String, date: String) {
        if let i = savedApplications.firstIndex(where: { $0.id == id }) {
            savedApplications[i].decisionDate = date
            persist()
        }
    }

    func loadApplication(_ app: SavedApplication) {
        embassyId         = app.embassyId
        vacLabel          = app.vacLabel
        visaTypeName      = app.visaTypeName
        applicationStatus = app.status
        statusHistory     = app.statusHistory
        submissionDate    = parseDateISO(app.submissionDate)
        persist()
    }

    // MARK: - Document helpers
    func saveDocument(_ doc: TrackedDocument) {
        trackedDocuments.append(doc)
        persist()
    }

    func deleteDocument(id: String) {
        trackedDocuments.removeAll { $0.id == id }
        persist()
    }
}
