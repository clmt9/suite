import SwiftUI

@main
struct FocusLockApp: App {
    @StateObject private var manager = FocusLockManager()
    @StateObject private var schedules = FocusScheduleStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(manager)
                .environmentObject(schedules)
        }
    }
}
