import Foundation

struct CivilDate: Equatable {
    var year: Int
    var month: Int
    var day: Int
}

struct CountEvent: Identifiable, Equatable {
    var id: String
    var title: String
    var year: Int
    var month: Int
    var day: Int

    var date: CivilDate { CivilDate(year: year, month: month, day: day) }
}

struct Presentation: Equatable {
    var menuLabel = ""
    var tooltip = ""
    var kicker = ""
    var headline = ""
    var unit = ""
    var dateLine = ""
    var dayDelta = 0
    var configured = false

    var countText: String {
        unit.isEmpty ? headline : "\(headline) \(unit)"
    }
}

enum EventMath {
    private static let weekdays = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
    private static let months = ["January", "February", "March", "April", "May", "June", "July",
                                 "August", "September", "October", "November", "December"]

    static func calendar() -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en_US")
        return calendar
    }

    static func isValid(_ date: CivilDate) -> Bool {
        guard (1...9999).contains(date.year), (1...12).contains(date.month), date.day >= 1 else {
            return false
        }
        let calendar = calendar()
        let parts = DateComponents(year: date.year, month: date.month, day: date.day)
        guard let resolved = calendar.date(from: parts) else { return false }
        let back = calendar.dateComponents([.year, .month, .day], from: resolved)
        return back.year == date.year && back.month == date.month && back.day == date.day
    }

    static func date(from civil: CivilDate) -> Date? {
        guard isValid(civil) else { return nil }
        return calendar().date(from: DateComponents(year: civil.year, month: civil.month, day: civil.day, hour: 12))
    }

    static func today(_ now: Date = Date()) -> CivilDate {
        let parts = calendar().dateComponents([.year, .month, .day], from: now)
        return CivilDate(year: parts.year ?? 0, month: parts.month ?? 0, day: parts.day ?? 0)
    }

    static func daysBetween(_ from: CivilDate, _ to: CivilDate) -> Int {
        guard let start = date(from: from), let end = date(from: to) else { return 0 }
        let calendar = calendar()
        let fromDay = calendar.startOfDay(for: start)
        let toDay = calendar.startOfDay(for: end)
        return calendar.dateComponents([.day], from: fromDay, to: toDay).day ?? 0
    }

    static func present(_ event: CountEvent?, today: CivilDate, includeTitle: Bool = true) -> Presentation {
        guard let event, isValid(event.date), isValid(today) else {
            var empty = Presentation()
            empty.menuLabel = "Set date"
            empty.tooltip = "Click to choose a countdown date"
            empty.kicker = "No countdown yet"
            empty.headline = "Not set"
            empty.dateLine = "Pick a date. The menu bar will show the days left."
            return empty
        }

        let title = trimmed(event.title)
        var result = Presentation()
        result.configured = true
        result.dayDelta = daysBetween(today, event.date)
        result.dateLine = format(event.date)
        let distance = result.dayDelta < 0 ? -result.dayDelta : result.dayDelta
        let count = groupDigits(distance)

        if result.dayDelta > 0 {
            let rest = countPhrase(distance, "day", "days")
            result.headline = count
            result.unit = distance == 1 ? "day" : "days"
            result.kicker = title.isEmpty ? "Days left" : "Until \(title)"
            result.menuLabel = menuLabel(title, rest, includeTitle)
            result.tooltip = title.isEmpty ? "\(rest) left · \(result.dateLine)"
                                            : "\(rest) until \(title) · \(result.dateLine)"
        } else if result.dayDelta == 0 {
            result.headline = "Today"
            result.kicker = title.isEmpty ? "That's today" : "\(title) is today"
            result.menuLabel = menuLabel(title, "today", includeTitle)
            result.tooltip = "\(result.kicker) · \(result.dateLine)"
        } else {
            let rest = countPhrase(distance, "day ago", "days ago")
            result.headline = count
            result.unit = distance == 1 ? "day ago" : "days ago"
            result.kicker = title.isEmpty ? "Days since" : "Since \(title)"
            result.menuLabel = menuLabel(title, rest, includeTitle)
            result.tooltip = title.isEmpty ? "\(rest) · \(result.dateLine)"
                                            : "\(rest) since \(title) · \(result.dateLine)"
        }
        return result
    }

    static func trimmed(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func limited(_ text: String, to maxCharacters: Int) -> String {
        guard maxCharacters > 0 else { return "" }
        if text.count <= maxCharacters { return text }
        return String(text.prefix(maxCharacters))
    }

    private static func format(_ date: CivilDate) -> String {
        guard let resolved = self.date(from: date) else { return "" }
        let weekday = calendar().component(.weekday, from: resolved)
        let name = weekdays[max(0, min(weekdays.count - 1, weekday - 1))]
        return "\(name), \(months[date.month - 1]) \(date.day), \(date.year)"
    }

    private static func groupDigits(_ value: Int) -> String {
        let digits = String(value)
        var out = ""
        for (index, character) in digits.enumerated() {
            if index > 0 && (digits.count - index) % 3 == 0 {
                out.append(",")
            }
            out.append(character)
        }
        return out
    }

    private static func countPhrase(_ count: Int, _ singular: String, _ plural: String) -> String {
        "\(groupDigits(count)) \(count == 1 ? singular : plural)"
    }

    private static func menuLabel(_ title: String, _ rest: String, _ includeTitle: Bool) -> String {
        includeTitle ? joinMenu(title, rest) : rest
    }

    private static func joinMenu(_ title: String, _ rest: String) -> String {
        let name = trimmed(title)
        if name.isEmpty { return rest }
        let budget = 32 - 1 - rest.count
        if budget < 1 { return rest }
        return truncate(name, budget) + " " + rest
    }

    private static func truncate(_ text: String, _ maxCharacters: Int) -> String {
        if text.count <= maxCharacters { return text }
        if maxCharacters <= 1 { return "…" }
        return String(text.prefix(maxCharacters - 1)) + "…"
    }
}
