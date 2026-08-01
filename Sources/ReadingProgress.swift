import Foundation
import Combine

// Engagement layer per ../PLAYBOOK.md: completion drive + competence feedback.
// One daily ring (today's hadith read & reflected) and evidence of real reading
// (lifetime count, per-collection progress). No points, no badge wall.

final class ReadingProgress: ObservableObject {
    @Published private(set) var readIDs: [String: Set<Int>] = [:]   // collection -> hadith ids
    @Published private(set) var readDays: Set<String> = []          // "yyyy-MM-dd"

    private let defaults: UserDefaults
    private static let idsKey = "hadith.read.ids.v1"
    private static let daysKey = "hadith.read.days.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let d = defaults.data(forKey: Self.idsKey),
           let v = try? JSONDecoder().decode([String: Set<Int>].self, from: d) {
            readIDs = v
        }
        if let d = defaults.data(forKey: Self.daysKey),
           let v = try? JSONDecoder().decode(Set<String>.self, from: d) {
            readDays = v
        }
    }

    static func dateKey(for date: Date, calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year!, c.month!, c.day!)
    }

    func markRead(id: Int, collection: String, on date: Date = Date()) {
        readIDs[collection, default: []].insert(id)
        readDays.insert(Self.dateKey(for: date))
        persist()
    }

    func isRead(id: Int, collection: String) -> Bool {
        readIDs[collection]?.contains(id) ?? false
    }

    func hasReadToday(_ date: Date = Date()) -> Bool {
        readDays.contains(Self.dateKey(for: date))
    }

    /// Lifetime hadiths read — evidence of real accomplishment, not app opens.
    var totalRead: Int { readIDs.values.reduce(0) { $0 + $1.count } }

    func readCount(in collection: String) -> Int { readIDs[collection]?.count ?? 0 }

    private func persist() {
        if let d = try? JSONEncoder().encode(readIDs) { defaults.set(d, forKey: Self.idsKey) }
        if let d = try? JSONEncoder().encode(readDays) { defaults.set(d, forKey: Self.daysKey) }
    }
}
