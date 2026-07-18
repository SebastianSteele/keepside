import SwiftUI
import AppKit

private struct EditorShell<Content: View>: View {
    let title: String
    let subtitle: String
    let canSave: Bool
    let save: () -> Void
    @ViewBuilder let content: Content
    @Environment(\.dismiss) private var dismiss

    init(title: String, subtitle: String, canSave: Bool, save: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.title = title
        self.subtitle = subtitle
        self.canSave = canSave
        self.save = save
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.system(size: 20, weight: .semibold, design: .rounded)).foregroundStyle(Palette.text)
                    Text(subtitle).font(.bodyRegular).foregroundStyle(Palette.secondary)
                }
                Spacer()
                Button("Cancel") { dismiss() }.buttonStyle(QuietButtonStyle())
                Button("Save") { save(); dismiss() }.buttonStyle(PrimaryButtonStyle()).disabled(!canSave)
            }
            .padding(24)
            Rectangle().fill(Palette.divider).frame(height: 1)
            ScrollView { content.padding(24) }
        }
        .frame(width: 720, height: 700)
        .background(Palette.canvas)
    }
}

struct ClientEditor: View {
    @Environment(ClientStore.self) private var store
    @State private var value: ClientRecord
    @State private var hasStartDate: Bool
    @State private var hasRenewalDate: Bool
    @State private var tagsText: String

    init(client: ClientRecord?) {
        let value = client ?? ClientRecord()
        _value = State(initialValue: value)
        _hasStartDate = State(initialValue: value.startDate != nil)
        _hasRenewalDate = State(initialValue: value.renewalDate != nil)
        _tagsText = State(initialValue: value.tags.joined(separator: ", "))
    }

    var body: some View {
        EditorShell(
            title: value.name.isEmpty ? "New client" : "Edit client",
            subtitle: "Keep the relationship, commercial context, and next move together.",
            canSave: !value.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
            save: save
        ) {
            VStack(alignment: .leading, spacing: 22) {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 18) {
                    FormField("Name") { TextField("Client or organization", text: $value.name).clientInput() }
                    FormField("Type") { Picker("", selection: $value.kind) { ForEach(ClientKind.allCases) { Text($0.label).tag($0) } }.labelsHidden() }
                    FormField("Status") { Picker("", selection: $value.status) { ForEach(ClientStatus.allCases) { Text($0.label).tag($0) } }.labelsHidden() }
                    FormField("Relationship health") { Picker("", selection: $value.health) { ForEach(ClientHealth.allCases) { Text($0.label).tag($0) } }.labelsHidden() }
                    FormField("Industry or field") { TextField("Optional", text: $value.industry).clientInput() }
                    FormField("Owner") { TextField("Who owns the relationship?", text: $value.owner).clientInput() }
                    FormField("Email") { TextField("name@example.com", text: $value.email).clientInput() }
                    FormField("Phone") { TextField("Optional", text: $value.phone).clientInput() }
                    FormField("Website") { TextField("example.com", text: $value.website).clientInput() }
                    FormField("Address") { TextField("Optional", text: $value.address).clientInput() }
                }
                FormField("Relationship summary") {
                    TextEditor(text: $value.summary).frame(minHeight: 70).scrollContentBackground(.hidden).clientInput()
                }
                FormField("Goals and desired outcome") {
                    TextEditor(text: $value.goals).frame(minHeight: 70).scrollContentBackground(.hidden).clientInput()
                }
                FormField("Next step") { TextField("The next clear action", text: $value.nextStep).clientInput() }
                FormField("Tags") { TextField("Retainer, priority, referral", text: $tagsText).clientInput() }
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 18) {
                    dateField("Start date", enabled: $hasStartDate, date: Binding(get: { value.startDate ?? Date() }, set: { value.startDate = $0 }))
                    dateField("Renewal or review", enabled: $hasRenewalDate, date: Binding(get: { value.renewalDate ?? Date() }, set: { value.renewalDate = $0 }))
                    FormField("Billing cycle") { Picker("", selection: $value.billingCycle) { ForEach(BillingCycle.allCases) { Text($0.label).tag($0) } }.labelsHidden() }
                    FormField("Relationship value") {
                        HStack { TextField("0", value: $value.value, format: .number).clientInput(); TextField("USD", text: $value.currency).frame(width: 62).clientInput() }
                    }
                }
            }
        }
    }

    private func dateField(_ label: String, enabled: Binding<Bool>, date: Binding<Date>) -> some View {
        FormField(label) {
            VStack(alignment: .leading, spacing: 7) {
                Toggle("Set date", isOn: enabled)
                if enabled.wrappedValue { DatePicker("", selection: date, displayedComponents: .date).labelsHidden() }
            }
        }
    }

    private func save() {
        value.startDate = hasStartDate ? (value.startDate ?? Date()) : nil
        value.renewalDate = hasRenewalDate ? (value.renewalDate ?? Date()) : nil
        value.tags = tagsText.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        store.upsertClient(value)
    }
}

struct WorkEditor: View {
    @Environment(ClientStore.self) private var store
    @State private var value: WorkItem
    @State private var hasDueDate: Bool

    init(item: WorkItem) {
        _value = State(initialValue: item)
        _hasDueDate = State(initialValue: item.dueDate != nil)
    }

    var body: some View {
        EditorShell(title: value.title.isEmpty ? "New work item" : "Edit work item", subtitle: "A clear commitment, owner, and due date.", canSave: !value.title.isEmpty, save: save) {
            VStack(alignment: .leading, spacing: 20) {
                FormField("Title") { TextField("What needs to happen?", text: $value.title).clientInput() }
                FormField("Client") { clientPicker(selection: $value.clientID) }
                HStack(alignment: .top, spacing: 18) {
                    FormField("Status") { Picker("", selection: $value.status) { ForEach(WorkStatus.allCases) { Text($0.label).tag($0) } }.labelsHidden() }.frame(maxWidth: .infinity)
                    FormField("Priority") { Picker("", selection: $value.priority) { ForEach(WorkPriority.allCases) { Text($0.label).tag($0) } }.labelsHidden() }.frame(maxWidth: .infinity)
                }
                FormField("Owner") { TextField("Who is responsible?", text: $value.assignee).clientInput() }
                FormField("Due date") {
                    Toggle("Set a due date", isOn: $hasDueDate)
                    if hasDueDate { DatePicker("", selection: Binding(get: { value.dueDate ?? Date() }, set: { value.dueDate = $0 }), displayedComponents: .date).labelsHidden() }
                }
                FormField("Details") { TextEditor(text: $value.details).frame(minHeight: 120).scrollContentBackground(.hidden).clientInput() }
            }
        }
    }

    private func save() { value.dueDate = hasDueDate ? (value.dueDate ?? Date()) : nil; store.upsertWork(value) }
}

struct MeetingEditor: View {
    @Environment(ClientStore.self) private var store
    @State private var value: MeetingRecord
    init(meeting: MeetingRecord) { _value = State(initialValue: meeting) }

    var body: some View {
        EditorShell(title: value.title.isEmpty ? "New meeting" : "Edit meeting", subtitle: "Plan the conversation and keep its outcome.", canSave: !value.title.isEmpty, save: { store.upsertMeeting(value) }) {
            VStack(alignment: .leading, spacing: 20) {
                FormField("Title") { TextField("Meeting purpose", text: $value.title).clientInput() }
                FormField("Client") { clientPicker(selection: $value.clientID) }
                HStack(alignment: .top, spacing: 18) {
                    FormField("Date and time") { DatePicker("", selection: $value.startDate).labelsHidden() }.frame(maxWidth: .infinity)
                    FormField("Duration") { Stepper("\(value.durationMinutes) minutes", value: $value.durationMinutes, in: 15...240, step: 15) }.frame(maxWidth: .infinity)
                }
                FormField("Location") { TextField("Office, phone, or video link", text: $value.location).clientInput() }
                FormField("Attendees") { TextField("Names", text: $value.attendees).clientInput() }
                FormField("Agenda") { TextEditor(text: $value.agenda).frame(minHeight: 80).scrollContentBackground(.hidden).clientInput() }
                FormField("Outcome") { TextEditor(text: $value.outcome).frame(minHeight: 80).scrollContentBackground(.hidden).clientInput() }
                FormField("Next step") { TextField("What happens after this?", text: $value.nextStep).clientInput() }
            }
        }
    }
}

struct NoteEditor: View {
    @Environment(ClientStore.self) private var store
    @State private var value: NoteRecord
    init(note: NoteRecord) { _value = State(initialValue: note) }

    var body: some View {
        EditorShell(title: value.title.isEmpty ? "New note" : "Edit note", subtitle: "Capture context in the client record, not across scattered tools.", canSave: !value.title.isEmpty, save: { store.upsertNote(value) }) {
            VStack(alignment: .leading, spacing: 20) {
                FormField("Title") { TextField("Note title", text: $value.title).clientInput() }
                HStack(alignment: .top, spacing: 18) {
                    FormField("Client") { clientPicker(selection: $value.clientID) }.frame(maxWidth: .infinity)
                    FormField("Type") { Picker("", selection: $value.kind) { ForEach(NoteKind.allCases) { Text($0.label).tag($0) } }.labelsHidden() }.frame(maxWidth: .infinity)
                }
                FormField("Note") { TextEditor(text: $value.body).frame(minHeight: 380).scrollContentBackground(.hidden).clientInput() }
            }
        }
    }
}

struct EmailEditor: View {
    @Environment(ClientStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var value: EmailRecord

    init(email: EmailRecord) { _value = State(initialValue: email) }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(value.direction == .outgoing ? "Write email" : "Log received email")
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                    Text("Keep the conversation attached to the client relationship.")
                        .font(.bodyRegular).foregroundStyle(Palette.secondary)
                }
                Spacer()
                Button("Cancel") { dismiss() }.buttonStyle(QuietButtonStyle())
                Button("Save") { store.upsertEmail(value); dismiss() }.buttonStyle(QuietButtonStyle()).disabled(value.subject.isEmpty)
                if value.direction == .outgoing {
                    Button("Open in Mail") { openInMail() }.buttonStyle(PrimaryButtonStyle()).disabled(value.to.isEmpty)
                }
            }
            .padding(24)
            Rectangle().fill(Palette.divider).frame(height: 1)
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(alignment: .top, spacing: 18) {
                        FormField("Direction") { Picker("", selection: $value.direction) { ForEach(EmailDirection.allCases) { Text($0.label).tag($0) } }.labelsHidden() }.frame(maxWidth: .infinity)
                        FormField("Client") { clientPicker(selection: $value.clientID) }.frame(maxWidth: .infinity)
                    }
                    FormField(value.direction == .outgoing ? "To" : "From") {
                        TextField("name@example.com", text: value.direction == .outgoing ? $value.to : $value.from).clientInput()
                    }
                    FormField("Subject") { TextField("Subject", text: $value.subject).clientInput() }
                    FormField("Message") { TextEditor(text: $value.body).frame(minHeight: 360).scrollContentBackground(.hidden).clientInput() }
                    if value.direction == .incoming {
                        FormField("Received") { DatePicker("", selection: $value.date).labelsHidden() }
                    }
                }
                .padding(24)
            }
        }
        .frame(width: 760, height: 700)
        .background(Palette.canvas)
        .foregroundStyle(Palette.text)
        .onAppear {
            if value.to.isEmpty, let client = store.client(value.clientID) { value.to = client.email }
        }
    }

    private func openInMail() {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = value.to
        components.queryItems = [URLQueryItem(name: "subject", value: value.subject), URLQueryItem(name: "body", value: value.body)]
        guard let url = components.url else { return }
        value.date = Date()
        store.upsertEmail(value)
        NSWorkspace.shared.open(url)
        dismiss()
    }
}

@ViewBuilder
private func clientPicker(selection: Binding<UUID?>) -> some View {
    ClientPicker(selection: selection)
}

private struct ClientPicker: View {
    @Environment(ClientStore.self) private var store
    @Binding var selection: UUID?
    var body: some View {
        Picker("", selection: $selection) {
            Text("No client").tag(UUID?.none)
            ForEach(store.clients) { client in Text(client.name).tag(Optional(client.id)) }
        }
        .labelsHidden()
    }
}
