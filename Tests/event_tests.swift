import Foundation

@main
struct TestMain {
    static func main() {
        runTests()
    }
}

var failures = 0

func runTests() {

func check(_ condition: Bool, _ label: String) {
    if !condition {
        failures += 1
        fputs("FAIL \(label)\n", stderr)
    }
}

let today = CivilDate(year: 2026, month: 11, day: 10)
check(EventMath.isValid(CivilDate(year: 2024, month: 2, day: 29)), "leap")
check(!EventMath.isValid(CivilDate(year: 2023, month: 2, day: 29)), "not leap")
check(EventMath.daysBetween(CivilDate(year: 2026, month: 11, day: 10), CivilDate(year: 2027, month: 2, day: 6)) == 88, "88 days")
check(EventMath.daysBetween(today, CivilDate(year: 2030, month: 1, day: 1)) == 1148, "1148 days")
check(EventMath.present(nil, today: today).menuLabel == "Set date", "empty menu")

let launch = CountEvent(id: "launch", title: "  Launch  ", year: 2027, month: 2, day: 6)
let future = EventMath.present(launch, today: today)
check(future.dayDelta == 88, "delta")
check(future.headline == "88", "headline")
check(future.unit == "days", "unit")
check(future.kicker == "Until Launch", "kicker")
check(future.menuLabel == "Launch 88 days", "menu")
check(future.dateLine == "Saturday, February 6, 2027", "date line")
check(EventMath.present(launch, today: today, includeTitle: false).menuLabel == "88 days", "hidden title")

let yesterday = CountEvent(id: "ship", title: "Ship", year: 2026, month: 11, day: 9)
let ago = EventMath.present(yesterday, today: today)
check(ago.dayDelta == -1, "ago delta")
check(ago.unit == "day ago", "ago unit")
check(ago.menuLabel == "Ship 1 day ago", "ago menu")
check(ago.kicker == "Since Ship", "ago kicker")

let sameDay = CountEvent(id: "now", title: "Party", year: 2026, month: 11, day: 10)
let todayPresentation = EventMath.present(sameDay, today: today)
check(todayPresentation.headline == "Today", "today headline")
check(todayPresentation.menuLabel == "Party today", "today menu")

let far = CountEvent(id: "far", title: "abcdefghijklmnopqrstuvwxyz", year: 2030, month: 1, day: 1)
check(EventMath.present(far, today: today).headline == "1,148", "grouped")

let directory = FileManager.default.temporaryDirectory.appendingPathComponent("countcount-swift-test", isDirectory: true)
try? FileManager.default.removeItem(at: directory)
try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
let url = directory.appendingPathComponent("event.json")
if case .missing = EventFile.read(from: url) {
    check(true, "missing file")
} else {
    check(false, "missing file")
}

let saved = CountEvent(id: "a", title: "  生日  ", year: 2026, month: 12, day: 1)
check(EventFile.write([saved], to: url), "write")
if case .loaded(let loaded) = EventFile.read(from: url) {
    check(loaded.count == 1, "one event")
    check(loaded[0].title == "生日", "trimmed")
    check(loaded[0].day == 1, "day")
} else {
    check(false, "reload")
}

let legacy = #"{"title":"exam","year":2026,"month":12,"day":22}"#.data(using: .utf8)!
if case .loaded(let legacyEvents) = EventFile.decode(legacy) {
    check(legacyEvents.count == 1 && legacyEvents[0].title == "exam", "legacy")
    check(!legacyEvents[0].id.isEmpty, "legacy id")
} else {
    check(false, "legacy decode")
}

let invalid = #"{"title":"x","year":2023,"month":2,"day":29}"#.data(using: .utf8)!
if case .corrupt = EventFile.decode(invalid) {
    check(true, "invalid date")
} else {
    check(false, "invalid date should fail")
}

let second = CountEvent(id: "b", title: "Trip", year: 2027, month: 1, day: 2)
check(EventFile.write([saved, second], to: url), "write two")
if case .loaded(let ordered) = EventFile.read(from: url) {
    check(ordered.map(\.id) == ["a", "b"], "order")
} else {
    check(false, "order reload")
}

let duplicate = [CountEvent(id: "a", title: "One", year: 2026, month: 1, day: 1),
                 CountEvent(id: "a", title: "Two", year: 2026, month: 1, day: 2)]
check(EventFile.normalized(duplicate) == nil, "duplicate id")
check(EventFile.write([], to: url), "write empty")
if case .loaded(let empty) = EventFile.read(from: url) {
    check(empty.isEmpty, "empty list")
} else {
    check(false, "empty reload")
}

try? FileManager.default.removeItem(at: directory)
if failures != 0 {
    fputs("\(failures) checks failed\n", stderr)
    exit(1)
}
print("ok")
}
