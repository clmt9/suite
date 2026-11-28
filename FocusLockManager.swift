import Foundation
import FamilyControls
import ManagedSettings
import SwiftUI

@MainActor
final class FocusLockManager: ObservableObject {
    @Published var selection = FamilyActivitySelection()
    @Published private(set) var isActive = false
    @Published private(set) var statusMessage: String?
    @Published private(set) var startedAt: Date?
    @Published private(set) var endsAt: Date?

    private let settings = ManagedSettingsStore()
    private let minimumManualDuration: TimeInterval = 15 * 60

    var canStopManually: Bool {
        guard let startedAt else { return true }
        return Date().timeIntervalSince(startedAt) >= minimumManualDuration
    }

    var remainingText: String {
        guard let endsAt else { return "Session sans limite" }
        let seconds = max(0, Int(endsAt.timeIntervalSinceNow))
        return String(format: "%02d:%02d:%02d", seconds / 3600, (seconds % 3600) / 60, seconds % 60)
    }

    func requestAuthorization() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            statusMessage = "Autorisation Screen Time accordée."
        } catch {
            statusMessage = "Autorisation impossible : \(error.localizedDescription)"
        }
    }

    func startSession(duration: TimeInterval) {
        guard !selection.applicationTokens.isEmpty else {
            statusMessage = "Sélectionne au moins une application."
            return
        }
        guard AuthorizationCenter.shared.authorizationStatus == .approved else {
            statusMessage = "Autorise d'abord l'accès Screen Time."
            return
        }

        startedAt = Date()
        endsAt = duration > 0 ? Date().addingTimeInterval(duration) : nil
        applyShields()
        isActive = true
        statusMessage = "Blocage activé sur les applications sélectionnées."
        if let endsAt {
            Task { [weak self] in
                let delay = max(0, endsAt.timeIntervalSinceNow)
                try? await Task.sleep(for: .seconds(delay))
                guard let self, self.isActive else { return }
                self.stopAutomatically()
            }
        }
    }

    func stopSessionManually() {
        guard isActive else { return }
        guard canStopManually else {
            statusMessage = "Tu pourras désactiver le blocage après les 15 premières minutes."
            return
        }
        clearShields()
        statusMessage = "Blocage désactivé."
    }

    private func stopAutomatically() {
        clearShields()
        statusMessage = "La session programmée est terminée."
    }

    private func applyShields() {
        settings.shield.applications = selection.applicationTokens
        settings.shield.applicationCategories = nil
        settings.shield.webDomains = selection.webDomainTokens
    }

    private func clearShields() {
        settings.clearAllSettings()
        isActive = false
        startedAt = nil
        endsAt = nil
    }
}
