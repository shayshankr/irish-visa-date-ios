import Foundation

private let utcCal: Calendar = {
    var c = Calendar(identifier: .gregorian)
    c.timeZone = TimeZone(identifier: "UTC")!
    return c
}()

func makeDate(_ year: Int, _ month: Int, _ day: Int) -> Date {
    var comps = DateComponents()
    comps.year = year; comps.month = month; comps.day = day
    return utcCal.date(from: comps)!
}

extension Date {
    var utcMidnight: Date {
        let c = utcCal.dateComponents([.year, .month, .day], from: self)
        return utcCal.date(from: c)!
    }

    private var utcWeekday: Int { utcCal.component(.weekday, from: self) }

    func isWorkingDay(holidays: Set<Date>) -> Bool {
        let wd = utcWeekday
        return wd != 1 && wd != 7 && !holidays.contains(utcMidnight)
    }

    func addWorkingDays(_ days: Int, holidays: Set<Date>) -> Date {
        guard days > 0 else { return self }
        var remaining = days - 1
        var current = utcMidnight
        while remaining > 0 {
            current = utcCal.date(byAdding: .day, value: 1, to: current)!
            if current.isWorkingDay(holidays: holidays) { remaining -= 1 }
        }
        return current
    }

    func subtractWorkingDays(_ days: Int, holidays: Set<Date>) -> Date {
        guard days > 0 else { return self }
        var remaining = days - 1
        var current = utcMidnight
        while remaining > 0 {
            current = utcCal.date(byAdding: .day, value: -1, to: current)!
            if current.isWorkingDay(holidays: holidays) { remaining -= 1 }
        }
        return current
    }

    func workingDaysBetween(to end: Date, holidays: Set<Date>) -> Int {
        var count = 0
        var cur = utcMidnight
        let target = end.utcMidnight
        guard target >= cur else { return 0 }
        while cur <= target {
            if cur.isWorkingDay(holidays: holidays) { count += 1 }
            cur = utcCal.date(byAdding: .day, value: 1, to: cur)!
        }
        return count
    }

    func formatted(style: DateFormatter.Style = .medium) -> String {
        let f = DateFormatter()
        f.dateStyle = style
        f.timeStyle = .none
        f.timeZone = TimeZone(identifier: "UTC")
        return f.string(from: self)
    }

    func isoString() -> String {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withFullDate]
        f.timeZone = TimeZone(identifier: "UTC")
        return f.string(from: self)
    }
}

func parseDateISO(_ s: String) -> Date? {
    let f = ISO8601DateFormatter()
    f.formatOptions = [.withFullDate]
    f.timeZone = TimeZone(identifier: "UTC")
    return f.date(from: s)
}
