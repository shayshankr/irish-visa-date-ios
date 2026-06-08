import Foundation

enum VisaType: String, CaseIterable, Identifiable, Codable {
    case shortStay      = "SHORT_STAY"
    case study          = "STUDY"
    case joinFamily     = "JOIN_FAMILY"
    case workPermit     = "WORK_PERMIT"
    case workingHoliday = "WORKING_HOLIDAY"
    case transit        = "TRANSIT"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .shortStay:      return "Short Stay C"
        case .study:          return "Study (D)"
        case .joinFamily:     return "Join Family (D)"
        case .workPermit:     return "Critical Skills / Work (D)"
        case .workingHoliday: return "Working Holiday (D)"
        case .transit:        return "Transit (A)"
        }
    }

    var minDays: Int {
        switch self {
        case .shortStay:      return SHORT_STAY_MIN_DAYS
        case .study:          return STUDY_MIN_DAYS
        case .joinFamily:     return JOIN_FAMILY_MIN_DAYS
        case .workPermit:     return WORK_PERMIT_MIN_DAYS
        case .workingHoliday: return WORKING_HOLIDAY_MIN_DAYS
        case .transit:        return TRANSIT_MIN_DAYS
        }
    }

    var maxDays: Int {
        switch self {
        case .shortStay:      return SHORT_STAY_MAX_DAYS
        case .study:          return STUDY_MAX_DAYS
        case .joinFamily:     return JOIN_FAMILY_MAX_DAYS
        case .workPermit:     return WORK_PERMIT_MAX_DAYS
        case .workingHoliday: return WORKING_HOLIDAY_MAX_DAYS
        case .transit:        return TRANSIT_MAX_DAYS
        }
    }

    var feeEur: Int {
        switch self {
        case .shortStay, .transit: return 60
        default:                   return 100
        }
    }
}
