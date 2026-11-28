import Foundation

struct FocusSchedule: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var startHour: Int
    var startMinute: Int
    var endHour: Int
    var endMinute: Int
    /// 1 = lundi ... 7 = dimanche (calendrier ISO)
    var weekdays: Set<Int>
    var isEnabled: Bool = true

    var isValid: Bool {
        (0...23).contains(startHour) &&
        (0...59).contains(startMinute) &&
        (0...23).contains(endHour) &&
        (0...59).contains(endMinute) &&
        !weekdays.isEmpty &&
        (startHour != endHour || startMinute != endMinute)
    }
}
