import SwiftUI

struct OverviewSummary: View {
    let groups: [OverviewSection: Int]
    let theme: WorkspaceTheme
    @Binding var focus: OverviewSection?
    @Binding var collapsed: Set<OverviewSection>
    @Environment(\.accessibilityReduceMotion) private var reduced

    var body: some View {
        let done = groups[.completed, default: 0]
        let total = groups.values.reduce(0,+)
        let fraction = Double(done) / Double(max(1,total))
        VStack(spacing: Space.md) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Space.sm) {
                    metric(.overdue)
                    metric(.today)
                    metric(.tomorrow)
                    metric(.upcoming, title: "Later")
                }
                VStack {
                    HStack { metric(.overdue); metric(.today) }
                    HStack { metric(.tomorrow); metric(.upcoming, title: "Later") }
                }
            }
            HStack(spacing: Space.md) {
                Button { select(.completed) } label: {
                    Text("\(done) of \(total) complete").fixedSize().monospacedDigit()
                }.buttonStyle(.plain).disabled(done == 0)
                GeometryReader { geo in
                    Capsule().fill(theme.line).overlay(alignment: .leading) {
                        Capsule().fill(theme.ink).frame(width: geo.size.width * fraction)
                            .animation(reduced ? nil : WorkspaceMotion.panel, value: fraction)
                    }
                }.frame(height: 4)
                Text(fraction, format: .percent.precision(.fractionLength(0))).monospacedDigit()
                if focus != nil {
                    Button("Show all") { focus = nil }.buttonStyle(.link)
                }
            }
            .workspaceType(.metadata)
            .foregroundStyle(focus == .completed ? theme.ink : theme.muted)
        }
    }

    private func select(_ section: OverviewSection) {
        withAnimation(reduced ? nil : WorkspaceMotion.page) {
            collapsed.remove(section)
            focus = focus == section ? nil : section
        }
    }

    private func metric(_ section: OverviewSection, title: String? = nil) -> some View {
        let count = groups[section, default: 0]
        let active = focus == section
        return Button { select(section) } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(title ?? section.rawValue).workspaceType(.metadata)
                    .foregroundStyle(active ? theme.actionInk : theme.muted).fixedSize()
                HStack {
                    Text(count, format: .number).workspaceType(.metric).monospacedDigit()
                        .contentTransition(reduced ? .identity : .numericText())
                        .animation(reduced ? nil : WorkspaceMotion.feedback, value: count)
                    if count > 0 && section == .overdue {
                        Image(systemName: "exclamationmark.circle").font(.body)
                    }
                }.foregroundStyle(active ? theme.actionInk : theme.ink)
            }
            .padding(.horizontal, Space.md).padding(.vertical, Space.sm)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(active ? theme.ink : theme.sidebar, in: RoundedRectangle(cornerRadius: Corner.panel))
        }.buttonStyle(.plain).disabled(count == 0 && !active)
    }
}
