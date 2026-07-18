import SwiftUI

enum Palette {
    static let canvas = Color(red: 0.055, green: 0.063, blue: 0.075)
    static let sidebar = Color(red: 0.043, green: 0.049, blue: 0.058)
    static let raised = Color.white.opacity(0.045)
    static let raisedHover = Color.white.opacity(0.075)
    static let divider = Color.white.opacity(0.105)
    static let text = Color(red: 0.94, green: 0.945, blue: 0.95)
    static let secondary = Color.white.opacity(0.60)
    static let tertiary = Color.white.opacity(0.36)
    static let accent = Color(red: 0.48, green: 0.86, blue: 0.71)
    static let accentMuted = accent.opacity(0.13)
    static let amber = Color(red: 0.94, green: 0.70, blue: 0.34)
    static let red = Color(red: 0.94, green: 0.42, blue: 0.42)
    static let blue = Color(red: 0.42, green: 0.68, blue: 0.95)
}

enum Layout {
    static let sidebarWidth: CGFloat = 224
    static let pagePadding: CGFloat = 32
    static let contentMaxWidth: CGFloat = 1280
    static let rowHeight: CGFloat = 48
}

extension Font {
    static let pageTitle = Font.system(size: 28, weight: .semibold, design: .rounded)
    static let sectionTitle = Font.system(size: 16, weight: .semibold, design: .rounded)
    static let bodyStrong = Font.system(size: 13, weight: .semibold)
    static let bodyRegular = Font.system(size: 13, weight: .regular)
    static let smallLabel = Font.system(size: 11, weight: .medium)
}

struct AppCanvas: View {
    var body: some View {
        ZStack(alignment: .topTrailing) {
            Palette.canvas
            Circle()
                .fill(Palette.accent.opacity(0.035))
                .frame(width: 480, height: 480)
                .blur(radius: 90)
                .offset(x: 170, y: -260)
        }
        .ignoresSafeArea()
    }
}

struct PageHeader: View {
    let eyebrow: String
    let title: String
    let detail: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(eyebrow.uppercased())
                .font(.smallLabel)
                .tracking(1.4)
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
        Text(text)
            .font(.smallLabel)
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.11), in: Capsule())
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
                .font(.system(size: size * 0.31, weight: .bold, design: .rounded))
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
            .foregroundStyle(Color.black.opacity(0.82))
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
            .background(configuration.isPressed ? Palette.raisedHover : Palette.raised, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Palette.divider) }
    }
}

struct FormLabel: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text.uppercased())
            .font(.smallLabel)
            .tracking(0.7)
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
