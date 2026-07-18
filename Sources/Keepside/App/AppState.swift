import SwiftUI
import Observation

enum AppSection: String, CaseIterable, Identifiable {
    case overview, clients, email, work, meetings, notes
    var id: String { rawValue }
    var title: String {
        switch self {
        case .overview: "Overview"
        case .clients: "Clients"
        case .email: "Email"
        case .work: "Work"
        case .meetings: "Meetings"
        case .notes: "Notes"
        }
    }
    var symbol: String {
        switch self {
        case .overview: "rectangle.3.group"
        case .clients: "person.2"
        case .email: "envelope"
        case .work: "checklist"
        case .meetings: "calendar"
        case .notes: "note.text"
        }
    }
}

@MainActor
@Observable
final class AppState {
    var section: AppSection = .overview
    var selectedClientID: UUID?
    var clientEditorPresented = false
    var workEditorPresented = false
    var meetingEditorPresented = false
    var noteEditorPresented = false
    var emailEditorPresented = false
    var settingsPresented = false
    var editingClient: ClientRecord?
    var editingWork: WorkItem?
    var editingMeeting: MeetingRecord?
    var editingNote: NoteRecord?
    var editingEmail: EmailRecord?

    func openClient(_ id: UUID) {
        selectedClientID = id
        section = .clients
    }

    func newClient() {
        editingClient = nil
        clientEditorPresented = true
    }

    func newWork(clientID: UUID? = nil) {
        editingWork = WorkItem(clientID: clientID)
        workEditorPresented = true
    }

    func newMeeting(clientID: UUID? = nil) {
        editingMeeting = MeetingRecord(clientID: clientID)
        meetingEditorPresented = true
    }

    func newNote(clientID: UUID? = nil) {
        editingNote = NoteRecord(clientID: clientID)
        noteEditorPresented = true
    }

    func newEmail(clientID: UUID? = nil) {
        editingEmail = EmailRecord(clientID: clientID)
        emailEditorPresented = true
    }
}
