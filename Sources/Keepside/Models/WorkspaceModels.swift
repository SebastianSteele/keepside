import Foundation

protocol LabeledOption: RawRepresentable, CaseIterable, Identifiable, Codable, Hashable where RawValue == String {
    var label: String { get }
}

extension LabeledOption {
    var id: String { rawValue }
}

enum ClientKind: String, LabeledOption {
    case organization, individual
    var label: String { self == .organization ? "Organization" : "Individual" }
}

enum ClientStatus: String, LabeledOption {
    case lead, active, onHold, completed, archived
    var label: String {
        switch self {
        case .lead: "Lead"
        case .active: "Active"
        case .onHold: "On hold"
        case .completed: "Completed"
        case .archived: "Archived"
        }
    }
}

enum ClientHealth: String, LabeledOption {
    case strong, watch, atRisk, notSet
    var label: String {
        switch self {
        case .strong: "Strong"
        case .watch: "Watch"
        case .atRisk: "At risk"
        case .notSet: "Not set"
        }
    }
}

enum BillingCycle: String, LabeledOption {
    case oneTime, weekly, monthly, quarterly, annual, notSet
    var label: String {
        switch self {
        case .oneTime: "One time"
        case .weekly: "Weekly"
        case .monthly: "Monthly"
        case .quarterly: "Quarterly"
        case .annual: "Annual"
        case .notSet: "Not set"
        }
    }
}

enum WorkStatus: String, LabeledOption {
    case planned, inProgress, waiting, done
    var label: String {
        switch self {
        case .planned: "Planned"
        case .inProgress: "In progress"
        case .waiting: "Waiting"
        case .done: "Done"
        }
    }
}

enum WorkPriority: String, LabeledOption {
    case low, normal, high, urgent
    var label: String { rawValue.capitalized }
}

enum NoteKind: String, LabeledOption {
    case update, decision, brief, general
    var label: String { rawValue.capitalized }
}

enum EmailDirection: String, LabeledOption {
    case outgoing, incoming
    var label: String { self == .outgoing ? "Sent" : "Received" }
}

struct ClientRecord: Identifiable, Codable, Hashable {
    var id = UUID()
    var name = ""
    var kind: ClientKind = .organization
    var status: ClientStatus = .lead
    var health: ClientHealth = .notSet
    var industry = ""
    var owner = ""
    var email = ""
    var phone = ""
    var website = ""
    var address = ""
    var summary = ""
    var goals = ""
    var nextStep = ""
    var tags: [String] = []
    var startDate: Date?
    var renewalDate: Date?
    var billingCycle: BillingCycle = .notSet
    var value: Double?
    var currency = "USD"
    var createdAt = Date()
    var updatedAt = Date()
}

struct ContactRecord: Identifiable, Codable, Hashable {
    var id = UUID()
    var clientID: UUID
    var name = ""
    var role = ""
    var email = ""
    var phone = ""
    var preferredChannel = "Email"
    var notes = ""
    var isPrimary = false
    var createdAt = Date()
}

struct WorkItem: Identifiable, Codable, Hashable {
    var id = UUID()
    var clientID: UUID?
    var title = ""
    var details = ""
    var assignee = ""
    var dueDate: Date?
    var status: WorkStatus = .planned
    var priority: WorkPriority = .normal
    var createdAt = Date()
    var completedAt: Date?
}

struct MeetingRecord: Identifiable, Codable, Hashable {
    var id = UUID()
    var clientID: UUID?
    var title = ""
    var startDate = Date()
    var durationMinutes = 30
    var location = ""
    var attendees = ""
    var agenda = ""
    var outcome = ""
    var nextStep = ""
    var createdAt = Date()
}

struct NoteRecord: Identifiable, Codable, Hashable {
    var id = UUID()
    var clientID: UUID?
    var title = ""
    var body = ""
    var kind: NoteKind = .general
    var createdAt = Date()
    var updatedAt = Date()
}

struct EmailRecord: Identifiable, Codable, Hashable {
    var id = UUID()
    var clientID: UUID?
    var contactID: UUID?
    var direction: EmailDirection = .outgoing
    var from = ""
    var to = ""
    var subject = ""
    var body = ""
    var date = Date()
    var createdAt = Date()
}

struct ActivityRecord: Identifiable, Codable, Hashable {
    var id = UUID()
    var clientID: UUID?
    var date = Date()
    var title: String
    var detail: String
}

struct WorkspaceSettings: Codable, Hashable {
    var operatorName = ""
    var defaultCurrency = "USD"
}

struct WorkspaceData: Codable, Hashable {
    var schemaVersion = 1
    var clients: [ClientRecord] = []
    var contacts: [ContactRecord] = []
    var workItems: [WorkItem] = []
    var meetings: [MeetingRecord] = []
    var notes: [NoteRecord] = []
    var emails: [EmailRecord] = []
    var activity: [ActivityRecord] = []
    var settings = WorkspaceSettings()
    var updatedAt = Date()
}
