import AppKit
import SwiftUI

struct PopoverView: View {
    @Environment(EventStore.self) private var store

    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            if let loadError = store.loadError {
                Text(loadError)
                    .font(.system(size: 12))
                    .foregroundStyle(.red)
                    .fixedSize(horizontal: false, vertical: true)
            }
            dates
            Rectangle()
                .fill(CountTheme.line(scheme))
                .frame(height: 1)
            HStack {
                Button("Quit", action: { NSApp.terminate(nil) })
                    .buttonStyle(CountButtonStyle())
                Spacer()
                Button("Settings", action: showSettings)
                    .buttonStyle(CountButtonStyle(prominent: true))
            }
        }
        .padding(16)
        .frame(width: 300)
        .foregroundStyle(CountTheme.foreground(scheme))
        .background(CountTheme.background(scheme))
    }

    private var header: some View {
        HStack(spacing: 10) {
            Image(nsImage: MenuBarIcon.image)
                .renderingMode(.template)
                .resizable()
                .frame(width: 18, height: 18)
                .foregroundStyle(CountTheme.foreground(scheme))
            Text("CountCount")
                .font(CountTheme.text(15, weight: .medium))
        }
    }

    @ViewBuilder
    private var dates: some View {
        if store.events.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text("No dates yet.")
                    .font(CountTheme.text(16, weight: .medium))
                Text("Open Settings to add a date. A future date counts down. A past date counts the days since.")
                    .font(.system(size: 12))
                    .foregroundStyle(CountTheme.muted(scheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 4)
        } else if store.events.count <= 4 {
            dateCards
        } else {
            ScrollView {
                dateCards
            }
            .frame(height: 420)
        }
    }

    private var dateCards: some View {
        VStack(spacing: 10) {
            ForEach(Array(store.events.enumerated()), id: \.element.id) { index, event in
                if index == 0 {
                    PrimaryDateCard(presentation: store.presentation(for: event),
                                    showsMenuCaption: store.events.count > 1)
                } else {
                    CompactDateCard(presentation: store.presentation(for: event))
                }
            }
        }
    }

    private func showSettings() {
        SettingsPresenter.shared.show()
    }
}

private struct PrimaryDateCard: View {
    var presentation: Presentation
    var showsMenuCaption: Bool
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(spacing: 0) {
            Text(presentation.kicker)
                .font(CountTheme.text(14))
                .multilineTextAlignment(.center)
            Text(presentation.headline)
                .font(CountTheme.display(size: presentation.headline.count >= 6 ? 28 : 36))
                .foregroundStyle(numberColor)
                .lineLimit(1)
                .padding(.top, 4)
            if !presentation.unit.isEmpty {
                Text(presentation.unit)
                    .font(CountTheme.text(12))
                    .foregroundStyle(CountTheme.muted(scheme))
                    .padding(.top, 2)
            }
            Text(presentation.dateLine)
                .font(CountTheme.text(12))
                .foregroundStyle(CountTheme.muted(scheme))
                .multilineTextAlignment(.center)
                .padding(.top, 8)
            if showsMenuCaption {
                Text("Shown in the menu bar")
                    .font(CountTheme.label())
                    .tracking(0.6)
                    .foregroundStyle(CountTheme.muted(scheme))
                    .padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var numberColor: Color {
        if presentation.dayDelta < 0 { return CountTheme.muted(scheme) }
        return CountTheme.foreground(scheme)
    }
}

private struct CompactDateCard: View {
    var presentation: Presentation
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(presentation.kicker)
                    .font(CountTheme.text(13, weight: .medium))
                    .lineLimit(1)
                Spacer(minLength: 8)
                Text(presentation.countText)
                    .font(CountTheme.text(13))
                    .foregroundStyle(presentation.dayDelta < 0 ? CountTheme.muted(scheme) : CountTheme.foreground(scheme))
                    .lineLimit(1)
            }
            Text(presentation.dateLine)
                .font(CountTheme.text(12))
                .foregroundStyle(CountTheme.muted(scheme))
                .lineLimit(1)
        }
        .padding(.vertical, 8)
        .overlay(alignment: .top) {
            Rectangle().fill(CountTheme.line(scheme)).frame(height: 1)
        }
    }
}

struct MenuLabel: View {
    @Environment(EventStore.self) private var store

    var body: some View {
        HStack(spacing: 4) {
            if store.showIcon {
                Image(nsImage: MenuBarIcon.image)
            }
            Text(store.menuPresentation.menuLabel)
                .font(.system(size: NSFont.systemFontSize, weight: .semibold).monospacedDigit())
        }
        .accessibilityLabel(store.menuPresentation.tooltip)
    }
}
