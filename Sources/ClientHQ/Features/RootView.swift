import SwiftUI

struct RootView: View {
    @Environment(ClientStore.self) private var store
    @Environment(AppState.self) private var appState

    var body: some View {
        @Bindable var appState = appState
        ZStack {
            AppCanvas()
            HStack(spacing: 0) {
                SidebarView(selection: $appState.section)
                    .frame(width: Layout.sidebarWidth)
                Rectangle().fill(Palette.divider).frame(width: 1)
                Group {
                    switch appState.section {
                    case .overview: OverviewView()
                    case .clients: ClientsView()
                    case .email: EmailView()
                    case .work: WorkView()
                    case .meetings: MeetingsView()
                    case .notes: NotesView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .sheet(isPresented: $appState.clientEditorPresented) {
            ClientEditor(client: appState.editingClient)
                .environment(store)
        }
        .sheet(isPresented: $appState.workEditorPresented) {
            WorkEditor(item: appState.editingWork ?? WorkItem())
                .environment(store)
        }
        .sheet(isPresented: $appState.meetingEditorPresented) {
            MeetingEditor(meeting: appState.editingMeeting ?? MeetingRecord())
                .environment(store)
        }
        .sheet(isPresented: $appState.noteEditorPresented) {
            NoteEditor(note: appState.editingNote ?? NoteRecord())
                .environment(store)
        }
        .sheet(isPresented: $appState.emailEditorPresented) {
            EmailEditor(email: appState.editingEmail ?? EmailRecord())
                .environment(store)
        }
        .sheet(isPresented: $appState.settingsPresented) {
            SettingsView()
                .environment(store)
        }
        .alert("Client HQ could not save", isPresented: Binding(
            get: { store.lastError != nil },
            set: { if !$0 { store.lastError = nil } }
        )) {
            Button("OK") { store.lastError = nil }
        } message: {
            Text(store.lastError ?? "Unknown error")
        }
    }
}

private struct SidebarView: View {
    @Environment(ClientStore.self) private var store
    @Environment(AppState.self) private var appState
    @Binding var selection: AppSection

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Palette.accent)
                    Image(systemName: "person.crop.rectangle.stack")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color.black.opacity(0.78))
                }
                .frame(width: 34, height: 34)
                VStack(alignment: .leading, spacing: 1) {
                    Text("CLIENT HQ").font(.system(size: 13, weight: .bold, design: .rounded)).tracking(1.1)
                    Text("Your client desk").font(.system(size: 10, weight: .medium)).foregroundStyle(Palette.tertiary)
                }
            }
            .foregroundStyle(Palette.text)
            .padding(.horizontal, 18)
            .padding(.top, 20)
            .padding(.bottom, 28)

            Text("WORKSPACE")
                .font(.system(size: 9, weight: .bold))
                .tracking(1.3)
                .foregroundStyle(Palette.tertiary)
                .padding(.horizontal, 19)
                .padding(.bottom, 8)

            VStack(spacing: 3) {
                ForEach(AppSection.allCases) { section in
                    Button {
                        withAnimation(.easeOut(duration: 0.16)) { selection = section }
                    } label: {
                        HStack(spacing: 11) {
                            Image(systemName: section.symbol)
                                .font(.system(size: 13, weight: .medium))
                                .frame(width: 18)
                            Text(section.title).font(.bodyRegular)
                            Spacer()
                            if section == .clients, !store.workspace.clients.isEmpty {
                                Text("\(store.workspace.clients.filter { $0.status != .archived }.count)")
                                    .font(.smallLabel)
                                    .foregroundStyle(selection == section ? Palette.accent : Palette.tertiary)
                            }
                        }
                        .foregroundStyle(selection == section ? Palette.text : Palette.secondary)
                        .padding(.horizontal, 12)
                        .frame(height: 36)
                        .background(selection == section ? Palette.raisedHover : Color.clear, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .overlay(alignment: .leading) {
                            if selection == section {
                                Capsule().fill(Palette.accent).frame(width: 2, height: 17).offset(x: -1)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 8)

            Spacer()

            Button { appState.newClient() } label: {
                Label("New client", systemImage: "plus")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(QuietButtonStyle())
            .padding(.horizontal, 12)
            .padding(.bottom, 10)

            Button { appState.settingsPresented = true } label: {
                HStack(spacing: 10) {
                    Image(systemName: "gearshape").frame(width: 18)
                    Text("Settings")
                    Spacer()
                }
                .font(.bodyRegular)
                .foregroundStyle(Palette.secondary)
                .padding(.horizontal, 12)
                .frame(height: 36)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 8)
            .padding(.bottom, 14)
        }
        .background(Palette.sidebar)
    }
}

struct SettingsView: View {
    @Environment(ClientStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var settings = WorkspaceSettings()
    @State private var confirmReset = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Settings").font(.system(size: 20, weight: .semibold, design: .rounded))
                    Text("One workspace, stored on this Mac.").font(.bodyRegular).foregroundStyle(Palette.secondary)
                }
                Spacer()
                Button("Done") { save(); dismiss() }.buttonStyle(PrimaryButtonStyle())
            }
            .padding(24)
            Rectangle().fill(Palette.divider).frame(height: 1)
            Form {
                Section("Workspace") {
                    TextField("Your name", text: $settings.operatorName)
                    TextField("Default currency", text: $settings.defaultCurrency)
                }
                Section("Data") {
                    LabeledContent("Storage", value: store.storageURL.path)
                    Button("Load sample workspace") { store.loadSampleWorkspace() }
                        .disabled(!store.workspace.clients.isEmpty)
                    Button("Clear workspace", role: .destructive) { confirmReset = true }
                }
                Section {
                    Text("Client HQ has no account, hosted backend, tracking, automation engine, or third-party data connection.")
                        .foregroundStyle(Palette.secondary)
                }
            }
            .formStyle(.grouped)
        }
        .frame(width: 620, height: 500)
        .background(Palette.canvas)
        .foregroundStyle(Palette.text)
        .onAppear { settings = store.workspace.settings }
        .alert("Clear the entire workspace?", isPresented: $confirmReset) {
            Button("Cancel", role: .cancel) {}
            Button("Clear", role: .destructive) { store.resetWorkspace() }
        } message: {
            Text("This removes every client, contact, email, work item, meeting, and note from Client HQ.")
        }
    }

    private func save() { store.updateSettings(settings) }
}
