import SwiftUI
import FamilyControls

struct ContentView: View {
    @EnvironmentObject private var manager: FocusLockManager
    @EnvironmentObject private var schedules: FocusScheduleStore

    @State private var showingPicker = false
    @State private var selectedDuration: TimeInterval = 60 * 60

    private let durations: [(String, TimeInterval)] = [
        ("15 minutes", 15 * 60),
        ("30 minutes", 30 * 60),
        ("1 heure", 60 * 60),
        ("2 heures", 2 * 60 * 60),
        ("4 heures", 4 * 60 * 60),
        ("8 heures", 8 * 60 * 60),
        ("Sans limite", 0)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.035, green: 0.04, blue: 0.055).ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 18) {
                        header
                        statusCard
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Applications à bloquer").font(.headline)
                                Spacer()
                                Text("\(manager.selection.applicationTokens.count) sélectionnée(s)")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Button {
                                showingPicker = true
                            } label: {
                                Label("Choisir mes applications", systemImage: "square.grid.2x2")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            Text("Le sélecteur Apple affiche les applications réellement disponibles pour la sélection.")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        .padding().background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Durée de session").font(.headline)
                            Picker("Durée", selection: $selectedDuration) {
                                ForEach(durations.indices, id: \.self) { index in
    Text(durations[index].0).tag(durations[index].1)
}
                                }
                            }
                            .pickerStyle(.menu)
                            Button("Démarrer une session") {
                                manager.startSession(duration: selectedDuration)
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(manager.selection.applicationTokens.isEmpty || manager.isActive)
                        }
                        .padding().background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))

                        if let message = manager.statusMessage {
                            Text(message).font(.footnote).foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding()
                }
            }
            .preferredColorScheme(.dark)
            .sheet(isPresented: $showingPicker) {
                NavigationStack {
                    FamilyActivityPicker(selection: $manager.selection)
                        .navigationTitle("Applications")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Terminé") { showingPicker = false }
                            }
                        }
                }
            }
            .task { await manager.requestAuthorization() }
        }
    }

    private var header: some View {
        HStack {
            Text("Focus").foregroundStyle(.white) + Text("Lock").foregroundStyle(Color.blue)
            Spacer()
            Text("iOS").font(.caption).foregroundStyle(.secondary)
        }
        .font(.largeTitle.bold())
    }

    private var statusCard: some View {
        VStack(spacing: 12) {
            Text(manager.isActive ? "ACTIVÉ" : "DÉSACTIVÉ")
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(manager.isActive ? .green : .white)
            Text(manager.isActive ? manager.remainingText : "Tes applications restent accessibles")
                .font(.subheadline).foregroundStyle(.secondary)
            Toggle("Mode concentration", isOn: Binding(
                get: { manager.isActive },
                set: { newValue in
                    if newValue { manager.startSession(duration: selectedDuration) }
                    else { manager.stopSessionManually() }
                }
            ))
            .tint(.green)
            .disabled(manager.isActive && !manager.canStopManually)
            if manager.isActive && !manager.canStopManually {
                Text("Désactivation disponible après 15 minutes.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(colors: [Color.blue.opacity(0.22), Color.white.opacity(0.05)],
                           startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 26)
        )
    }
}
