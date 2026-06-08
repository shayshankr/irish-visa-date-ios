import SwiftUI

enum AppScreen: Equatable {
    case tracker
    case granted
    case refused
    case checklist
    case decisionsWeb(url: String)
    case appList
    case faq
    case notificationSettings
    case travelPlanner
    case communityTimes
    case docTracker
    case costCalculator
    case visaValidity
}

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @State private var screen: AppScreen = .tracker
    @State private var checklistVisaType: VisaType = .shortStay

    var body: some View {
        Group {
            if !appState.onboardingDone {
                OnboardingView(onComplete: { appState.markOnboardingDone() })
            } else {
                switch screen {
                case .tracker:
                    VisaTrackerView(
                        onNavigate: { screen = $0 },
                        onOpenChecklist: { vt in checklistVisaType = vt; screen = .checklist },
                        onOpenDecisions: { url in screen = .decisionsWeb(url: url) }
                    )
                case .granted:
                    VisaGrantedView(
                        onBack: { screen = .tracker },
                        onVisaValidity: { screen = .visaValidity }
                    )
                case .refused:
                    VisaRefusedView(onBack: { screen = .tracker })
                case .checklist:
                    ChecklistView(visaType: checklistVisaType, onBack: { screen = .tracker })
                case .decisionsWeb(let url):
                    DecisionsWebView(url: url, onBack: { screen = .tracker })
                case .appList:
                    ApplicationListView(
                        onBack: { screen = .tracker },
                        onLoad: { app in appState.loadApplication(app); screen = .tracker }
                    )
                case .faq:
                    FaqView(onBack: { screen = .tracker })
                case .notificationSettings:
                    NotificationSettingsView(onBack: { screen = .tracker })
                case .travelPlanner:
                    TravelPlannerView(onBack: { screen = .tracker })
                case .communityTimes:
                    CommunityTimesView(onBack: { screen = .tracker })
                case .docTracker:
                    DocumentTrackerView(onBack: { screen = .tracker })
                case .costCalculator:
                    CostCalculatorView(onBack: { screen = .tracker })
                case .visaValidity:
                    VisaValidityView(onBack: { screen = .tracker })
                }
            }
        }
    }
}
