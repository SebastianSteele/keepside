import Foundation
import Observation

@MainActor
@Observable
final class ClientStore {
    private(set) var workspace: WorkspaceData
    private(set) var storageURL: URL
    var lastError: String?

    init(storageURL: URL? = nil) {
        let resolvedURL = storageURL ?? Self.defaultStorageURL()
        self.storageURL = resolvedURL
        self.workspace = Self.load(from: resolvedURL) ?? WorkspaceData()
    }

    var clients: [ClientRecord] {
        workspace.clients.sorted {
            if $0.status == $1.status { return $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
            return ClientStatus.allCases.firstIndex(of: $0.status)! < ClientStatus.allCases.firstIndex(of: $1.status)!
        }
    }

    var openWork: [WorkItem] {
        workspace.workItems.filter { $0.status != .done }.sorted(by: Self.workSort)
    }

    var upcomingMeetings: [MeetingRecord] {
        workspace.meetings.filter { $0.startDate >= Calendar.current.startOfDay(for: Date()) }.sorted { $0.startDate < $1.startDate }
    }

    func client(_ id: UUID?) -> ClientRecord? {
        guard let id else { return nil }
        return workspace.clients.first { $0.id == id }
    }

    func contacts(for clientID: UUID) -> [ContactRecord] {
        workspace.contacts.filter { $0.clientID == clientID }.sorted {
            if $0.isPrimary != $1.isPrimary { return $0.isPrimary }
            return $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
        }
    }

    func work(for clientID: UUID) -> [WorkItem] {
        workspace.workItems.filter { $0.clientID == clientID }.sorted(by: Self.workSort)
    }

    func meetings(for clientID: UUID) -> [MeetingRecord] {
        workspace.meetings.filter { $0.clientID == clientID }.sorted { $0.startDate > $1.startDate }
    }

    func notes(for clientID: UUID) -> [NoteRecord] {
        workspace.notes.filter { $0.clientID == clientID }.sorted { $0.updatedAt > $1.updatedAt }
    }

    func emails(for clientID: UUID) -> [EmailRecord] {
        workspace.emails.filter { $0.clientID == clientID }.sorted { $0.date > $1.date }
    }

    func upsertClient(_ client: ClientRecord) {
        var value = client
        value.name = value.name.trimmingCharacters(in: .whitespacesAndNewlines)
        value.updatedAt = Date()
        if let index = workspace.clients.firstIndex(where: { $0.id == value.id }) {
            workspace.clients[index] = value
            log("Client updated", detail: value.name, clientID: value.id)
        } else {
            workspace.clients.append(value)
            log("Client added", detail: value.name, clientID: value.id)
        }
        commit()
    }

    func deleteClient(_ id: UUID) {
        guard let name = client(id)?.name else { return }
        workspace.clients.removeAll { $0.id == id }
        workspace.contacts.removeAll { $0.clientID == id }
        workspace.workItems.removeAll { $0.clientID == id }
        workspace.meetings.removeAll { $0.clientID == id }
        workspace.notes.removeAll { $0.clientID == id }
        workspace.emails.removeAll { $0.clientID == id }
        workspace.activity.removeAll { $0.clientID == id }
        log("Client removed", detail: name, clientID: nil)
        commit()
    }

    func upsertContact(_ contact: ContactRecord) {
        var value = contact
        value.name = value.name.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.isPrimary {
            for index in workspace.contacts.indices where workspace.contacts[index].clientID == value.clientID {
                workspace.contacts[index].isPrimary = false
            }
        }
        if let index = workspace.contacts.firstIndex(where: { $0.id == value.id }) {
            workspace.contacts[index] = value
        } else {
            workspace.contacts.append(value)
        }
        log("Contact saved", detail: value.name, clientID: value.clientID)
        commit()
    }

    func deleteContact(_ id: UUID) {
        guard let value = workspace.contacts.first(where: { $0.id == id }) else { return }
        workspace.contacts.removeAll { $0.id == id }
        log("Contact removed", detail: value.name, clientID: value.clientID)
        commit()
    }

    func upsertWork(_ item: WorkItem) {
        var value = item
        value.title = value.title.trimmingCharacters(in: .whitespacesAndNewlines)
        value.completedAt = value.status == .done ? (value.completedAt ?? Date()) : nil
        if let index = workspace.workItems.firstIndex(where: { $0.id == value.id }) {
            workspace.workItems[index] = value
        } else {
            workspace.workItems.append(value)
        }
        log(value.status == .done ? "Work completed" : "Work saved", detail: value.title, clientID: value.clientID)
        commit()
    }

    func deleteWork(_ id: UUID) {
        guard let value = workspace.workItems.first(where: { $0.id == id }) else { return }
        workspace.workItems.removeAll { $0.id == id }
        log("Work removed", detail: value.title, clientID: value.clientID)
        commit()
    }

    func upsertMeeting(_ meeting: MeetingRecord) {
        var value = meeting
        value.title = value.title.trimmingCharacters(in: .whitespacesAndNewlines)
        if let index = workspace.meetings.firstIndex(where: { $0.id == value.id }) {
            workspace.meetings[index] = value
        } else {
            workspace.meetings.append(value)
        }
        log("Meeting saved", detail: value.title, clientID: value.clientID)
        commit()
    }

    func deleteMeeting(_ id: UUID) {
        guard let value = workspace.meetings.first(where: { $0.id == id }) else { return }
        workspace.meetings.removeAll { $0.id == id }
        log("Meeting removed", detail: value.title, clientID: value.clientID)
        commit()
    }

    func upsertNote(_ note: NoteRecord) {
        var value = note
        value.title = value.title.trimmingCharacters(in: .whitespacesAndNewlines)
        value.updatedAt = Date()
        if let index = workspace.notes.firstIndex(where: { $0.id == value.id }) {
            workspace.notes[index] = value
        } else {
            workspace.notes.append(value)
        }
        log("Note saved", detail: value.title, clientID: value.clientID)
        commit()
    }

    func deleteNote(_ id: UUID) {
        guard let value = workspace.notes.first(where: { $0.id == id }) else { return }
        workspace.notes.removeAll { $0.id == id }
        log("Note removed", detail: value.title, clientID: value.clientID)
        commit()
    }

    func upsertEmail(_ email: EmailRecord) {
        var value = email
        value.subject = value.subject.trimmingCharacters(in: .whitespacesAndNewlines)
        if let index = workspace.emails.firstIndex(where: { $0.id == value.id }) {
            workspace.emails[index] = value
        } else {
            workspace.emails.append(value)
        }
        log(value.direction == .outgoing ? "Email recorded" : "Email received", detail: value.subject, clientID: value.clientID)
        commit()
    }

    func deleteEmail(_ id: UUID) {
        guard let value = workspace.emails.first(where: { $0.id == id }) else { return }
        workspace.emails.removeAll { $0.id == id }
        log("Email removed", detail: value.subject, clientID: value.clientID)
        commit()
    }

    func updateSettings(_ settings: WorkspaceSettings) {
        workspace.settings = settings
        commit()
    }

    func loadSampleWorkspace() {
        guard workspace.clients.isEmpty else { return }
        workspace = Self.sampleWorkspace()
        commit()
    }

    func resetWorkspace() {
        workspace = WorkspaceData(settings: workspace.settings)
        commit()
    }

    func export(to url: URL) throws {
        let data = try Self.encoder.encode(workspace)
        try data.write(to: url, options: .atomic)
    }

    func importWorkspace(from url: URL) throws {
        let data = try Data(contentsOf: url)
        workspace = try Self.decoder.decode(WorkspaceData.self, from: data)
        commit()
    }

    private func log(_ title: String, detail: String, clientID: UUID?) {
        workspace.activity.insert(ActivityRecord(clientID: clientID, title: title, detail: detail), at: 0)
        if workspace.activity.count > 500 { workspace.activity.removeLast(workspace.activity.count - 500) }
    }

    private func commit() {
        workspace.updatedAt = Date()
        do {
            let directory = storageURL.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try Self.encoder.encode(workspace).write(to: storageURL, options: .atomic)
            lastError = nil
        } catch {
            lastError = error.localizedDescription
        }
    }

    private static func workSort(_ lhs: WorkItem, _ rhs: WorkItem) -> Bool {
        switch (lhs.dueDate, rhs.dueDate) {
        case let (left?, right?): left < right
        case (_?, nil): true
        case (nil, _?): false
        case (nil, nil): lhs.createdAt > rhs.createdAt
        }
    }

    private static func defaultStorageURL() -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        return base.appendingPathComponent("ClientHQ", isDirectory: true).appendingPathComponent("workspace.json")
    }

    private static func load(from url: URL) -> WorkspaceData? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? decoder.decode(WorkspaceData.self, from: data)
    }

    private static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()

    private static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    private static func sampleWorkspace() -> WorkspaceData {
        let northstar = ClientRecord(
            name: "Northstar Studio", status: .active, health: .strong, industry: "Creative services",
            owner: "You", email: "hello@northstar.example", website: "northstar.example",
            summary: "Brand and content partnership for the fall launch.",
            goals: "Clarify positioning and prepare the launch campaign.",
            nextStep: "Approve the campaign direction", tags: ["Retainer", "Priority"],
            startDate: Calendar.current.date(byAdding: .month, value: -3, to: Date()),
            renewalDate: Calendar.current.date(byAdding: .month, value: 2, to: Date()),
            billingCycle: .monthly, value: 4800
        )
        let harbor = ClientRecord(
            name: "Harbor & Co.", status: .active, health: .watch, industry: "Professional services",
            owner: "You", email: "team@harbor.example",
            summary: "Ongoing advisory engagement.", goals: "Simplify the client onboarding experience.",
            nextStep: "Confirm the revised timeline", tags: ["Advisory"],
            startDate: Calendar.current.date(byAdding: .month, value: -1, to: Date()),
            billingCycle: .monthly, value: 3200
        )
        let willow = ClientRecord(
            name: "Willow House", status: .lead, health: .notSet, industry: "Hospitality",
            email: "studio@willow.example", summary: "New website and guest experience enquiry.",
            nextStep: "Send discovery summary", tags: ["New business"]
        )
        let contact = ContactRecord(clientID: northstar.id, name: "Maya Chen", role: "Founder", email: "maya@northstar.example", phone: "+1 555 0142", isPrimary: true)
        let now = Date()
        let work = [
            WorkItem(clientID: harbor.id, title: "Confirm revised timeline", details: "Share the two delivery options.", dueDate: Calendar.current.date(byAdding: .day, value: 1, to: now), status: .inProgress, priority: .high),
            WorkItem(clientID: northstar.id, title: "Review campaign direction", dueDate: Calendar.current.date(byAdding: .day, value: 2, to: now), priority: .normal),
            WorkItem(clientID: willow.id, title: "Send discovery summary", dueDate: Calendar.current.date(byAdding: .day, value: 4, to: now), priority: .normal)
        ]
        let meeting = MeetingRecord(clientID: northstar.id, title: "Launch working session", startDate: Calendar.current.date(byAdding: .hour, value: 26, to: now)!, durationMinutes: 45, location: "Video call", attendees: "Maya Chen", agenda: "Choose the campaign direction and confirm owners.")
        let note = NoteRecord(clientID: harbor.id, title: "Onboarding review", body: "The current handoff asks clients for the same information twice. Consolidate intake into one clear first step.", kind: .decision)
        return WorkspaceData(
            clients: [northstar, harbor, willow], contacts: [contact], workItems: work,
            meetings: [meeting], notes: [note],
            emails: [EmailRecord(clientID: northstar.id, contactID: contact.id, direction: .incoming, from: contact.email, to: "you@example.com", subject: "Campaign direction", body: "The second direction feels closest to where we want to go. Let's review it together tomorrow.", date: Calendar.current.date(byAdding: .hour, value: -5, to: now)!)],
            activity: [ActivityRecord(clientID: harbor.id, title: "Decision recorded", detail: "Onboarding review")]
        )
    }
}
