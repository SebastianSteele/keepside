import SwiftUI

private struct Page<Content: View>: View {
    @ViewBuilder let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        ScrollView { content.frame(maxWidth: Layout.contentMaxWidth, alignment: .leading).padding(Layout.pagePadding).frame(maxWidth: .infinity, alignment: .topLeading) }
    }
}

struct OverviewView: View {
    @Environment(ClientStore.self) private var store
    @Environment(AppState.self) private var appState
    private var greeting: String {
        let name = store.workspace.settings.operatorName.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? "Your client desk" : "Good to see you, \(name)"
    }

    var body: some View {
        Page {
            VStack(alignment: .leading, spacing: 34) {
                HStack(alignment: .bottom) {
                    PageHeader(eyebrow: Date().formatted(.dateTime.weekday(.wide).month(.wide).day()), title: greeting, detail: "The relationships and commitments that need your attention.")
                    Spacer()
                    Button("New client") { appState.newClient() }.buttonStyle(PrimaryButtonStyle())
                }
                if store.workspace.clients.isEmpty {
                    QuietEmptyState(symbol: "person.2", title: "Start with your first client", detail: "Add a real client or load a sample workspace to explore Client HQ.", actionTitle: "Load sample workspace", action: store.loadSampleWorkspace)
                        .frame(minHeight: 420)
                } else {
                    HStack(alignment: .top, spacing: 34) {
                        VStack(alignment: .leading, spacing: 26) {
                            dueWork
                            upcomingMeetings
                        }.frame(maxWidth: .infinity)
                        VStack(alignment: .leading, spacing: 26) {
                            clientPulse
                            recentActivity
                        }.frame(width: 360)
                    }
                }
            }
        }
    }

    private var dueWork: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeading("Work that needs attention", detail: "Open commitments, ordered by due date") { Button("Add work") { appState.newWork() }.buttonStyle(.plain).foregroundStyle(Palette.accent) }
            ForEach(store.openWork.prefix(6)) { item in
                Button { appState.editingWork = item; appState.workEditorPresented = true } label: { WorkRow(item: item) }.buttonStyle(.plain)
            }
            if store.openWork.isEmpty { Text("Nothing is waiting on you.").font(.bodyRegular).foregroundStyle(Palette.secondary).padding(.vertical, 22) }
        }
    }

    private var upcomingMeetings: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeading("Upcoming meetings") { Button("Schedule") { appState.newMeeting() }.buttonStyle(.plain).foregroundStyle(Palette.accent) }
            ForEach(store.upcomingMeetings.prefix(4)) { MeetingRow(meeting: $0) }
            if store.upcomingMeetings.isEmpty { Text("No meetings scheduled.").font(.bodyRegular).foregroundStyle(Palette.secondary).padding(.vertical, 22) }
        }
    }

    private var clientPulse: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeading("Client pulse")
            ForEach(store.clients.filter { $0.status == .active }.prefix(5)) { client in
                Button { appState.openClient(client.id) } label: {
                    HStack(spacing: 10) {
                        ClientMark(name: client.name, size: 30)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(client.name).font(.bodyStrong).foregroundStyle(Palette.text)
                            Text(client.nextStep.isEmpty ? "No next step recorded" : client.nextStep).font(.smallLabel).foregroundStyle(Palette.secondary).lineLimit(1)
                        }
                        Spacer(); Circle().fill(client.health.color).frame(width: 7, height: 7)
                    }.padding(.vertical, 9).overlay(alignment: .bottom) { Rectangle().fill(Palette.divider).frame(height: 1) }
                }.buttonStyle(.plain)
            }
        }
    }

    private var recentActivity: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeading("Recent activity")
            ForEach(store.workspace.activity.prefix(5)) { event in
                VStack(alignment: .leading, spacing: 2) {
                    Text(event.title).font(.bodyStrong).foregroundStyle(Palette.text)
                    Text(event.detail + "  ·  " + event.date.formatted(.relative(presentation: .named))).font(.smallLabel).foregroundStyle(Palette.tertiary)
                }.frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 9).overlay(alignment: .bottom) { Rectangle().fill(Palette.divider).frame(height: 1) }
            }
        }
    }
}

struct ClientsView: View {
    @Environment(ClientStore.self) private var store
    @Environment(AppState.self) private var appState
    @State private var search = ""
    private var visible: [ClientRecord] { store.clients.filter { search.isEmpty || $0.name.localizedCaseInsensitiveContains(search) || $0.tags.joined(separator: " ").localizedCaseInsensitiveContains(search) } }

    var body: some View {
        HStack(spacing: 0) {
            VStack(spacing: 0) {
                HStack { Text("Clients").font(.system(size: 20, weight: .semibold, design: .rounded)); Spacer(); Button { appState.newClient() } label: { Image(systemName: "plus") }.buttonStyle(.plain).foregroundStyle(Palette.accent) }.padding(20)
                TextField("Search clients", text: $search).clientInput().padding(.horizontal, 14).padding(.bottom, 12)
                Rectangle().fill(Palette.divider).frame(height: 1)
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(visible) { client in
                            Button { appState.selectedClientID = client.id } label: {
                                HStack(spacing: 11) {
                                    ClientMark(name: client.name, size: 32)
                                    VStack(alignment: .leading, spacing: 3) { Text(client.name).font(.bodyStrong); Text(client.nextStep.isEmpty ? client.status.label : client.nextStep).font(.smallLabel).foregroundStyle(Palette.secondary).lineLimit(1) }
                                    Spacer(); Circle().fill(client.health.color).frame(width: 7, height: 7)
                                }.foregroundStyle(Palette.text).padding(.horizontal, 14).frame(height: 58).background(appState.selectedClientID == client.id ? Palette.raisedHover : Color.clear).overlay(alignment: .bottom) { Rectangle().fill(Palette.divider).frame(height: 1) }
                            }.buttonStyle(.plain)
                        }
                    }
                }
            }.frame(width: 310).background(Palette.sidebar)
            Rectangle().fill(Palette.divider).frame(width: 1)
            if let client = store.client(appState.selectedClientID) ?? visible.first {
                ClientDetail(client: client).onAppear { if appState.selectedClientID == nil { appState.selectedClientID = client.id } }
            } else {
                QuietEmptyState(symbol: "person.crop.rectangle", title: "No clients yet", detail: "Create a client to keep contacts, work, meetings, email, and notes in one place.", actionTitle: "New client", action: appState.newClient)
            }
        }
    }
}

private struct ClientDetail: View {
    @Environment(ClientStore.self) private var store
    @Environment(AppState.self) private var appState
    let client: ClientRecord
    @State private var confirmDelete = false

    var body: some View {
        Page {
            VStack(alignment: .leading, spacing: 28) {
                HStack(alignment: .top, spacing: 16) {
                    ClientMark(name: client.name, size: 56)
                    VStack(alignment: .leading, spacing: 7) { Text(client.name).font(.pageTitle); HStack { StatusBadge(text: client.status.label, color: client.status.color); StatusBadge(text: client.health.label, color: client.health.color); if !client.industry.isEmpty { Text(client.industry).font(.bodyRegular).foregroundStyle(Palette.secondary) } } }
                    Spacer()
                    Menu { Button("Edit client") { appState.editingClient = client; appState.clientEditorPresented = true }; Button("Delete client", role: .destructive) { confirmDelete = true } } label: { Image(systemName: "ellipsis").padding(8) }
                }
                HStack(spacing: 9) {
                    Button { appState.newEmail(clientID: client.id) } label: { Label("Email", systemImage: "envelope") }.buttonStyle(PrimaryButtonStyle())
                    Button { appState.newWork(clientID: client.id) } label: { Label("Add work", systemImage: "checkmark.circle") }.buttonStyle(QuietButtonStyle())
                    Button { appState.newMeeting(clientID: client.id) } label: { Label("Meeting", systemImage: "calendar") }.buttonStyle(QuietButtonStyle())
                    Button { appState.newNote(clientID: client.id) } label: { Label("Note", systemImage: "note.text") }.buttonStyle(QuietButtonStyle())
                }
                HStack(alignment: .top, spacing: 34) {
                    VStack(alignment: .leading, spacing: 26) {
                        textSection("Next step", client.nextStep, empty: "No next step recorded.")
                        textSection("Relationship", client.summary, empty: "Add a short description of the relationship.")
                        textSection("Goals", client.goals, empty: "No goals recorded.")
                        relatedWork
                        relatedEmails
                    }.frame(maxWidth: .infinity)
                    VStack(alignment: .leading, spacing: 22) {
                        SectionHeading("Details")
                        fact("Owner", client.owner); fact("Email", client.email); fact("Phone", client.phone); fact("Website", client.website); fact("Billing", client.billingCycle.label); if let value = client.value { fact("Value", value.formatted(.currency(code: client.currency))) }
                        SectionHeading("Contacts", detail: "\(store.contacts(for: client.id).count) people")
                        ForEach(store.contacts(for: client.id)) { contact in VStack(alignment: .leading, spacing: 2) { Text(contact.name).font(.bodyStrong); Text([contact.role, contact.email].filter { !$0.isEmpty }.joined(separator: " · ")).font(.smallLabel).foregroundStyle(Palette.secondary) }.padding(.vertical, 5) }
                    }.frame(width: 300)
                }
            }
        }
        .alert("Delete \(client.name)?", isPresented: $confirmDelete) { Button("Cancel", role: .cancel) {}; Button("Delete", role: .destructive) { store.deleteClient(client.id); appState.selectedClientID = nil } } message: { Text("Its contacts, work, meetings, email history, and notes will also be removed.") }
    }
    private func textSection(_ title: String, _ value: String, empty: String) -> some View { VStack(alignment: .leading, spacing: 10) { SectionHeading(title); Text(value.isEmpty ? empty : value).font(.bodyRegular).foregroundStyle(value.isEmpty ? Palette.tertiary : Palette.secondary).textSelection(.enabled) } }
    private func fact(_ label: String, _ value: String) -> some View { HStack(alignment: .firstTextBaseline) { Text(label).font(.smallLabel).foregroundStyle(Palette.tertiary).frame(width: 66, alignment: .leading); Text(value.isEmpty ? "Not set" : value).font(.bodyRegular).foregroundStyle(value.isEmpty ? Palette.tertiary : Palette.text).textSelection(.enabled) } }
    private var relatedWork: some View { VStack(alignment: .leading, spacing: 0) { SectionHeading("Open work"); ForEach(store.work(for: client.id).filter { $0.status != .done }.prefix(4)) { WorkRow(item: $0) } } }
    private var relatedEmails: some View { VStack(alignment: .leading, spacing: 0) { SectionHeading("Recent email"); ForEach(store.emails(for: client.id).prefix(3)) { EmailRow(email: $0) }; if store.emails(for: client.id).isEmpty { Text("No email recorded.").font(.bodyRegular).foregroundStyle(Palette.tertiary).padding(.vertical, 14) } } }
}

struct EmailView: View {
    @Environment(ClientStore.self) private var store
    @Environment(AppState.self) private var appState
    var body: some View { Page { VStack(alignment: .leading, spacing: 28) { HStack(alignment: .bottom) { PageHeader(eyebrow: "Communications", title: "Email", detail: "Client conversations kept with the relationship record."); Spacer(); Button("Write email") { appState.newEmail() }.buttonStyle(PrimaryButtonStyle()) }; SectionHeading("History", detail: "Compose in Client HQ, send with your default mail app"); ForEach(store.workspace.emails.sorted { $0.date > $1.date }) { email in Button { appState.editingEmail = email; appState.emailEditorPresented = true } label: { EmailRow(email: email) }.buttonStyle(.plain) }; if store.workspace.emails.isEmpty { QuietEmptyState(symbol: "envelope", title: "No email recorded", detail: "Write an email or log a received message to start a client communication history.", actionTitle: "Write email", action: { appState.newEmail() }).frame(height: 360) } } } }
}

struct WorkView: View {
    @Environment(ClientStore.self) private var store; @Environment(AppState.self) private var appState
    var body: some View { Page { VStack(alignment: .leading, spacing: 28) { HStack(alignment: .bottom) { PageHeader(eyebrow: "Delivery", title: "Work", detail: "Every commitment, owner, and due date in one list."); Spacer(); Button("Add work") { appState.newWork() }.buttonStyle(PrimaryButtonStyle()) }; ForEach(WorkStatus.allCases) { status in let items = store.workspace.workItems.filter { $0.status == status }.sorted { ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture) }; if !items.isEmpty { VStack(alignment: .leading, spacing: 0) { SectionHeading(status.label, detail: "\(items.count)"); ForEach(items) { item in Button { appState.editingWork = item; appState.workEditorPresented = true } label: { WorkRow(item: item) }.buttonStyle(.plain) } } } }; if store.workspace.workItems.isEmpty { QuietEmptyState(symbol: "checklist", title: "No work yet", detail: "Create the next clear commitment for any client.", actionTitle: "Add work", action: { appState.newWork() }).frame(height: 360) } } } }
}

struct MeetingsView: View {
    @Environment(ClientStore.self) private var store; @Environment(AppState.self) private var appState
    var body: some View { Page { VStack(alignment: .leading, spacing: 28) { HStack(alignment: .bottom) { PageHeader(eyebrow: "Conversations", title: "Meetings", detail: "Plan the agenda, then keep outcomes and next steps."); Spacer(); Button("Schedule meeting") { appState.newMeeting() }.buttonStyle(PrimaryButtonStyle()) }; SectionHeading("Schedule"); ForEach(store.workspace.meetings.sorted { $0.startDate > $1.startDate }) { meeting in Button { appState.editingMeeting = meeting; appState.meetingEditorPresented = true } label: { MeetingRow(meeting: meeting) }.buttonStyle(.plain) }; if store.workspace.meetings.isEmpty { QuietEmptyState(symbol: "calendar", title: "No meetings", detail: "Schedule a client conversation and define its purpose.", actionTitle: "Schedule meeting", action: { appState.newMeeting() }).frame(height: 360) } } } }
}

struct NotesView: View {
    @Environment(ClientStore.self) private var store; @Environment(AppState.self) private var appState
    var body: some View { Page { VStack(alignment: .leading, spacing: 28) { HStack(alignment: .bottom) { PageHeader(eyebrow: "Context", title: "Notes", detail: "Updates, decisions, and briefs that stay attached to clients."); Spacer(); Button("New note") { appState.newNote() }.buttonStyle(PrimaryButtonStyle()) }; SectionHeading("Latest notes"); ForEach(store.workspace.notes.sorted { $0.updatedAt > $1.updatedAt }) { note in Button { appState.editingNote = note; appState.noteEditorPresented = true } label: { HStack(alignment: .top, spacing: 14) { Image(systemName: "note.text").foregroundStyle(Palette.accent); VStack(alignment: .leading, spacing: 5) { HStack { Text(note.title).font(.bodyStrong); StatusBadge(text: note.kind.label); Spacer(); Text(note.updatedAt.shortDate).font(.smallLabel).foregroundStyle(Palette.tertiary) }; Text(note.body).font(.bodyRegular).foregroundStyle(Palette.secondary).lineLimit(2); Text(store.client(note.clientID)?.name ?? "General").font(.smallLabel).foregroundStyle(Palette.tertiary) } }.foregroundStyle(Palette.text).padding(.vertical, 13).overlay(alignment: .bottom) { Rectangle().fill(Palette.divider).frame(height: 1) } }.buttonStyle(.plain) }; if store.workspace.notes.isEmpty { QuietEmptyState(symbol: "note.text", title: "No notes", detail: "Record an update, decision, or client brief.", actionTitle: "New note", action: { appState.newNote() }).frame(height: 360) } } } }
}

struct WorkRow: View {
    @Environment(ClientStore.self) private var store; let item: WorkItem
    var body: some View { HStack(spacing: 11) { Circle().stroke(item.priority.color, lineWidth: 1.5).frame(width: 13, height: 13); VStack(alignment: .leading, spacing: 2) { Text(item.title).font(.bodyStrong).foregroundStyle(Palette.text); Text(store.client(item.clientID)?.name ?? "General").font(.smallLabel).foregroundStyle(Palette.secondary) }; Spacer(); if let due = item.dueDate { Text(due.shortDay).font(.smallLabel).foregroundStyle(due < Calendar.current.startOfDay(for: Date()) ? Palette.red : Palette.tertiary) }; StatusBadge(text: item.priority.label, color: item.priority.color) }.padding(.vertical, 11).overlay(alignment: .bottom) { Rectangle().fill(Palette.divider).frame(height: 1) } }
}

struct MeetingRow: View {
    @Environment(ClientStore.self) private var store; let meeting: MeetingRecord
    var body: some View { HStack(spacing: 14) { VStack(spacing: 1) { Text(meeting.startDate.formatted(.dateTime.day())).font(.system(size: 18, weight: .semibold, design: .rounded)); Text(meeting.startDate.formatted(.dateTime.month(.abbreviated)).uppercased()).font(.system(size: 9, weight: .bold)).foregroundStyle(Palette.accent) }.frame(width: 36); VStack(alignment: .leading, spacing: 3) { Text(meeting.title).font(.bodyStrong); Text([meeting.startDate.timeOnly, store.client(meeting.clientID)?.name, meeting.location].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " · ")).font(.smallLabel).foregroundStyle(Palette.secondary) }; Spacer(); Text("\(meeting.durationMinutes) min").font(.smallLabel).foregroundStyle(Palette.tertiary) }.foregroundStyle(Palette.text).padding(.vertical, 11).overlay(alignment: .bottom) { Rectangle().fill(Palette.divider).frame(height: 1) } }
}

struct EmailRow: View {
    @Environment(ClientStore.self) private var store; let email: EmailRecord
    var body: some View { HStack(spacing: 12) { Image(systemName: email.direction == .outgoing ? "arrow.up.right" : "arrow.down.left").font(.system(size: 11, weight: .bold)).foregroundStyle(email.direction == .outgoing ? Palette.blue : Palette.accent).frame(width: 24, height: 24).background(Palette.raised, in: Circle()); VStack(alignment: .leading, spacing: 3) { Text(email.subject.isEmpty ? "No subject" : email.subject).font(.bodyStrong).foregroundStyle(Palette.text); Text([store.client(email.clientID)?.name, email.direction == .outgoing ? email.to : email.from].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " · ")).font(.smallLabel).foregroundStyle(Palette.secondary) }; Spacer(); Text(email.date.shortDate).font(.smallLabel).foregroundStyle(Palette.tertiary) }.padding(.vertical, 11).overlay(alignment: .bottom) { Rectangle().fill(Palette.divider).frame(height: 1) } }
}
