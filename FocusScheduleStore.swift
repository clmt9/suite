import Foundation
import Combine

@MainActor
final class FocusScheduleStore: ObservableObject {
    @Published private(set) var schedules: [FocusSchedule] = []
    static let maximumCount = 7
    private let key = "focuslock.schedules.v1"

    init() { load() }

    func add(_ schedule: FocusSchedule) throws {
        guard schedules.count < Self.maximumCount else {
            throw ScheduleError.maximumReached
        }
        guard schedule.isValid else {
            throw ScheduleError.invalid
        }
        schedules.append(schedule)
        save()
    }

    func setEnabled(_ enabled: Bool, for id: UUID) {
        guard let index = schedules.firstIndex(where: { $0.id == id }) else { return }
        schedules[index].isEnabled = enabled
        save()
    }

    func delete(_ id: UUID) {
        schedules.removeAll { $0.id == id }
        save()
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([FocusSchedule].self, from: data) else { return }
        schedules = Array(decoded.prefix(Self.maximumCount))
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(schedules) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    enum ScheduleError: LocalizedError {
        case maximumReached, invalid
        var errorDescription: String? {
            switch self {
            case .maximumReached: return "Tu peux enregistrer au maximum 7 programmations."
            case .invalid: return "Vérifie les heures et sélectionne au moins un jour."
            }
        }
    }
}
