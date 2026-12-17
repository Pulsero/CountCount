import Foundation

enum EventFile {
    static let maximumCount = 30

    enum ReadResult {
        case missing
        case loaded([CountEvent])
        case corrupt
    }

    static func read(from url: URL) -> ReadResult {
        guard FileManager.default.fileExists(atPath: url.path) else { return .missing }
        guard let data = try? Data(contentsOf: url), !data.isEmpty else { return .corrupt }
        return decode(data)
    }

    static func write(_ events: [CountEvent], to url: URL) -> Bool {
        guard let normalized = normalized(events), let data = encode(normalized) else { return false }
        let directory = url.deletingLastPathComponent()
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let temporary = url.appendingPathExtension("tmp")
            try data.write(to: temporary, options: .atomic)
            if FileManager.default.fileExists(atPath: url.path) {
                _ = try FileManager.default.replaceItemAt(url, withItemAt: temporary)
            } else {
                try FileManager.default.moveItem(at: temporary, to: url)
            }
            return true
        } catch {
            return false
        }
    }

    static func normalized(_ events: [CountEvent]) -> [CountEvent]? {
        guard events.count <= maximumCount else { return nil }
        var seen = Set<String>()
        var cleaned: [CountEvent] = []
        cleaned.reserveCapacity(events.count)
        for event in events {
            var item = event
            item.id = EventMath.trimmed(item.id)
            if item.id.isEmpty {
                item.id = UUID().uuidString
            }
            item.title = EventMath.limited(EventMath.trimmed(item.title), to: 40)
            guard item.id.count <= 64, !seen.contains(item.id), EventMath.isValid(item.date) else {
                return nil
            }
            seen.insert(item.id)
            cleaned.append(item)
        }
        return cleaned
    }

    static func decode(_ data: Data) -> ReadResult {
        let decoder = JSONDecoder()
        if let payload = try? decoder.decode(Payload.self, from: data) {
            guard let events = normalized(payload.events.map(\.event)) else { return .corrupt }
            return .loaded(events)
        }
        if let legacy = try? decoder.decode(StoredEvent.self, from: data),
           legacy.title != nil, legacy.year != nil, legacy.month != nil, legacy.day != nil {
            guard let events = normalized([legacy.event]) else { return .corrupt }
            return .loaded(events)
        }
        return .corrupt
    }

    private static func encode(_ events: [CountEvent]) -> Data? {
        let payload = Payload(events: events.map(StoredEvent.init))
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard var data = try? encoder.encode(payload) else { return nil }
        data.append(0x0A)
        return data
    }

    private struct Payload: Codable {
        var events: [StoredEvent]
    }

    private struct StoredEvent: Codable {
        var id: String?
        var title: String?
        var year: Int?
        var month: Int?
        var day: Int?

        var event: CountEvent {
            CountEvent(id: id ?? "",
                       title: title ?? "",
                       year: year ?? 0,
                       month: month ?? 0,
                       day: day ?? 0)
        }

        init(_ event: CountEvent) {
            id = event.id
            title = event.title
            year = event.year
            month = event.month
            day = event.day
        }
    }
}
