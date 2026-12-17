import AppKit
import Foundation
import Observation

@MainActor
@Observable
final class EventStore {
    static let showIconKey = "showIcon"
    static let showTitleKey = "showTitle"

    private(set) var events: [CountEvent] = []
    private(set) var loadError: String?
    var today: CivilDate
    var showIcon: Bool {
        didSet { UserDefaults.standard.set(showIcon, forKey: Self.showIconKey) }
    }
    var showTitle: Bool {
        didSet { UserDefaults.standard.set(showTitle, forKey: Self.showTitleKey) }
    }

    private let fileURL: URL
    private var midnightTimer: Timer?

    init(fileURL: URL? = nil) {
        UserDefaults.standard.register(defaults: [
            Self.showIconKey: true,
            Self.showTitleKey: true,
        ])
        showIcon = UserDefaults.standard.bool(forKey: Self.showIconKey)
        showTitle = UserDefaults.standard.bool(forKey: Self.showTitleKey)
        self.fileURL = fileURL ?? Self.defaultFileURL()
        today = EventMath.today()
        reload()
        scheduleMidnightRefresh()
        let center = NotificationCenter.default
        center.addObserver(forName: .NSCalendarDayChanged, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.refreshDay() }
        }
        NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.refreshDay() }
        }
    }

    var menuPresentation: Presentation {
        EventMath.present(events.first, today: today, includeTitle: showTitle)
    }

    func presentation(for event: CountEvent) -> Presentation {
        EventMath.present(event, today: today, includeTitle: true)
    }

    func reload() {
        switch EventFile.read(from: fileURL) {
        case .missing:
            events = []
            loadError = nil
        case .loaded(let loaded):
            events = loaded
            loadError = nil
        case .corrupt:
            loadError = "Couldn't read saved dates."
        }
    }

    @discardableResult
    func replace(with events: [CountEvent]) -> Bool {
        guard EventFile.write(events, to: fileURL) else { return false }
        switch EventFile.read(from: fileURL) {
        case .loaded(let loaded):
            self.events = loaded
            loadError = nil
            return true
        default:
            loadError = "Couldn't read saved dates."
            return false
        }
    }

    func refreshDay() {
        today = EventMath.today()
        scheduleMidnightRefresh()
    }

    private func scheduleMidnightRefresh() {
        midnightTimer?.invalidate()
        let calendar = EventMath.calendar()
        let start = calendar.startOfDay(for: Date())
        let next = calendar.date(byAdding: .day, value: 1, to: start) ?? Date().addingTimeInterval(86_400)
        let interval = max(1, next.timeIntervalSinceNow + 0.5)
        midnightTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { [weak self] _ in
            Task { @MainActor in self?.refreshDay() }
        }
    }

    private static func defaultFileURL() -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
        return base.appendingPathComponent("CountCount", isDirectory: true)
            .appendingPathComponent("event.json")
    }
}
