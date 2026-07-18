import SwiftUI

@main
struct ClientHQApp: App {
    @State private var store = ClientStore()
    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup("Client HQ") {
            RootView()
                .environment(store)
                .environment(appState)
                .preferredColorScheme(.dark)
                .frame(minWidth: 1080, minHeight: 700)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1320, height: 820)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New Client") { appState.newClient() }
                    .keyboardShortcut("n", modifiers: [.command, .shift])
                Button("New Work Item") { appState.newWork() }
                    .keyboardShortcut("t", modifiers: [.command, .shift])
                Button("New Meeting") { appState.newMeeting() }
                    .keyboardShortcut("m", modifiers: [.command, .shift])
                Button("New Email") { appState.newEmail() }
                    .keyboardShortcut("e", modifiers: [.command, .shift])
                Button("New Note") { appState.newNote() }
                    .keyboardShortcut("d", modifiers: [.command, .shift])
            }
        }
    }
}
