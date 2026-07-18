import SwiftUI

enum Palette {
    static let canvas = Color(red: 0.965, green: 0.953, blue: 0.925)
    static let sidebar = Color(red: 0.925, green: 0.905, blue: 0.865)
    static let raised = Color.white.opacity(0.55)
    static let raisedHover = Color.black.opacity(0.055)
    static let divider = Color.black.opacity(0.12)
    static let text = Color(red: 0.12, green: 0.115, blue: 0.105)
    static let secondary = Color.black.opacity(0.58)
    static let tertiary = Color.black.opacity(0.38)
    static let accent = Color(red: 0.52, green: 0.075, blue: 0.12)
    static let accentMuted = accent.opacity(0.09)
    static let amber = Color(red: 0.64, green: 0.39, blue: 0.08)
    static let red = Color(red: 0.68, green: 0.12, blue: 0.10)
    static let blue = Color(red: 0.20, green: 0.37, blue: 0.48)
}

enum Layout {
    static let sidebarWidth: CGFloat = 224
    static let pagePadding: CGFloat = 32
    static let contentMaxWidth: CGFloat = 1280
    static let rowHeight: CGFloat = 48
}

extension Font {
    static let pageTitle = Font.system(size: 30, weight: .semibold, design: .serif)
    static let sectionTitle = Font.system(size: 16, weight: .semibold)
    static let bodyStrong = Font.system(size: 13, weight: .semibold)
    static let bodyRegular = Font.system(size: 13, weight: .regular)
    static let smallLabel = Font.system(size: 11, weight: .medium)
}

struct AppCanvas: View {
    var body: some View {
        Palette.canvas.ignoresSafeArea()
    }
}

struct PageHeader: View {
    let eyebrow: String
    let title: String
    let detail: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(eyebrow)
                .font(.smallLabel)
                .foregroundStyle(Palette.accent)
            Text(title)
                .font(.pageTitle)
                .foregroundStyle(Palette.text)
            Text(detail)
                .font(.bodyRegular)
                .foregroundStyle(Palette.secondary)
        }
    }
}

struct SectionHeading<Trailing: View>: View {
    let title: String
    let detail: String?
    @ViewBuilder let trailing: Trailing

    init(_ title: String, detail: String? = nil, @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.detail = detail
        self.trailing = trailing()
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.sectionTitle).foregroundStyle(Palette.text)
                if let detail { Text(detail).font(.smallLabel).foregroundStyle(Palette.tertiary) }
            }
            Spacer()
            trailing
        }
        .padding(.bottom, 10)
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.divider).frame(height: 1) }
    }
}

extension SectionHeading where Trailing == EmptyView {
    init(_ title: String, detail: String? = nil) {
        self.init(title, detail: detail) { EmptyView() }
    }
}

struct StatusBadge: View {
    let text: String
    var color: Color = Palette.secondary

    var body: some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 6, height: 6)
            Text(text).font(.smallLabel)
        }
        .foregroundStyle(color)
    }
}

struct ClientMark: View {
    let name: String
    var size: CGFloat = 34

    private var initials: String {
        let words = name.split(separator: " ").prefix(2)
        let value = words.compactMap(\.first).map(String.init).joined()
        return value.isEmpty ? "?" : value.uppercased()
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.30, style: .continuous)
                .fill(Palette.accentMuted)
            Text(initials)
                .font(.system(size: size * 0.31, weight: .semibold, design: .serif))
                .foregroundStyle(Palette.accent)
        }
        .frame(width: size, height: size)
    }
}

struct QuietEmptyState: View {
    let symbol: String
    let title: String
    let detail: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 11) {
            Image(systemName: symbol)
                .font(.system(size: 22, weight: .light))
                .foregroundStyle(Palette.tertiary)
            Text(title).font(.bodyStrong).foregroundStyle(Palette.text)
            Text(detail)
                .font(.bodyRegular)
                .foregroundStyle(Palette.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 360)
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.top, 5)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(36)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.bodyStrong)
            .foregroundStyle(Color.white)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Palette.accent.opacity(configuration.isPressed ? 0.72 : 1), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

struct QuietButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.bodyStrong)
            .foregroundStyle(Palette.text)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(configuration.isPressed ? Palette.raisedHover : Color.clear, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Palette.divider) }
    }
}

struct FormLabel: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text)
            .font(.smallLabel)
            .foregroundStyle(Palette.tertiary)
    }
}

struct FormField<Content: View>: View {
    let label: String
    @ViewBuilder let content: Content

    init(_ label: String, @ViewBuilder content: () -> Content) {
        self.label = label
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            FormLabel(label)
            content
        }
    }
}

extension View {
    func clientInput() -> some View {
        self
            .textFieldStyle(.plain)
            .font(.bodyRegular)
            .foregroundStyle(Palette.text)
            .padding(.horizontal, 11)
            .padding(.vertical, 9)
            .background(Palette.raised, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Palette.divider) }
    }
}

extension ClientStatus {
    var color: Color {
        switch self {
        case .lead: Palette.blue
        case .active: Palette.accent
        case .onHold: Palette.amber
        case .completed: Palette.secondary
        case .archived: Palette.tertiary
        }
    }
}

extension ClientHealth {
    var color: Color {
        switch self {
        case .strong: Palette.accent
        case .watch: Palette.amber
        case .atRisk: Palette.red
        case .notSet: Palette.tertiary
        }
    }
}

extension WorkPriority {
    var color: Color {
        switch self {
        case .low: Palette.tertiary
        case .normal: Palette.blue
        case .high: Palette.amber
        case .urgent: Palette.red
        }
    }
}

extension Date {
    var shortDay: String { formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()) }
    var shortDate: String { formatted(.dateTime.month(.abbreviated).day().year()) }
    var timeOnly: String { formatted(.dateTime.hour().minute()) }
}
