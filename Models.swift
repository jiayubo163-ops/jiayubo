import Foundation
import FirebaseFirestore

struct DayTask: Identifiable {
    var id: String
    var ownerId: String
    var title: String
    var note: String
    var createdAt: Date
    var completedDates: [String]
    var photoURLs: [String: String]

    init(id: String, data: [String: Any]) {
        self.id = id
        ownerId = data["ownerId"] as? String ?? ""
        title = data["title"] as? String ?? "未命名任务"
        note = data["note"] as? String ?? ""
        createdAt = (data["createdAt"] as? Timestamp)?.dateValue() ?? .now
        completedDates = data["completedDates"] as? [String] ?? []
        photoURLs = data["photoURLs"] as? [String: String] ?? [:]
    }

    func isCompleted(on date: Date = .now) -> Bool {
        completedDates.contains(DateKey.string(from: date))
    }
}

enum DateKey {
    static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = .current
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()
    static func string(from date: Date) -> String { formatter.string(from: date) }
}
