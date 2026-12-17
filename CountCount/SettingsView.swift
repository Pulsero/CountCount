import AppKit
import SwiftUI

struct SettingsView: View {
    @Environment(EventStore.self) private var store
    @State private var draftTitle = ""
    @State private var draftDate = Date()
    @State private var selectedID: String?
    @State private var message: String?
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                datesSection
                editor
                menuSection
                aboutSection
            }
            .padding(28)
            .frame(width: 420)
        }
        .frame(width: 440, height: 720)
        .background(CountTheme.background(scheme))
        .foregroundStyle(CountTheme.foreground(scheme))
        .onChange(of: store.events.map(\.id)) { _, ids in
            if let selectedID, !ids.contains(selectedID) {
                self.selectedID = nil
            }
        }
    }

    private var datesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel(title: "Dates")
            Text("The first date is shown in the menu bar. Move a date up to put it there. Future dates count down. Past dates count the days since.")
                .font(.system(size: 12))
                .foregroundStyle(CountTheme.muted(scheme))
                .fixedSize(horizontal: false, vertical: true)
            if store.events.isEmpty {
                Text("No dates yet.")
                    .font(CountTheme.text(16))
                    .foregroundStyle(CountTheme.muted(scheme))
            } else {
                ScrollView {
                    VStack(spacing: 6) {
                        ForEach(Array(store.events.enumerated()), id: \.element.id) { index, event in
                            dateRow(index: index, event: event)
                        }
                    }
                }
                .frame(maxHeight: 168)
            }
        }
    }

    private func dateRow(index: Int, event: CountEvent) -> some View {
        let presentation = store.presentation(for: event)
        let selected = selectedID == event.id
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text(presentation.kicker)
                    .font(CountTheme.text(14, weight: .medium))
                    .lineLimit(1)
                Spacer(minLength: 8)
                Button("Up") { move(index, by: -1) }
                    .buttonStyle(CountButtonStyle(compact: true))
                    .disabled(index == 0)
                Button("Down") { move(index, by: 1) }
                    .buttonStyle(CountButtonStyle(compact: true))
                    .disabled(index == store.events.count - 1)
                Button("Remove") { remove(event.id) }
                    .buttonStyle(CountButtonStyle(compact: true))
            }
            Text(presentation.dateLine)
                .font(CountTheme.text(12))
                .foregroundStyle(CountTheme.muted(scheme))
                .lineLimit(1)
            Text(presentation.countText)
                .font(CountTheme.text(12))
                .foregroundStyle(CountTheme.muted(scheme))
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(selected ? CountTheme.foreground(scheme).opacity(0.06) : CountTheme.card(scheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(selected ? CountTheme.foreground(scheme).opacity(0.8) : CountTheme.line(scheme), lineWidth: 1)
        )
        .contentShape(Rectangle())
        .onTapGesture { select(event) }
    }

    private var editor: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel(title: "Name")
            TextField("Birthday, launch, trip", text: $draftTitle)
                .textFieldStyle(.plain)
                .font(CountTheme.text(14))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(CountTheme.card(scheme), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(CountTheme.line(scheme), lineWidth: 1)
                )
                .onChange(of: draftTitle) { _, newValue in
                    let limited = EventMath.limited(newValue, to: 40)
                    if limited != newValue { draftTitle = limited }
                }
            SectionLabel(title: "Date")
            DatePicker("Date", selection: $draftDate, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .labelsHidden()
                .tint(CountTheme.foreground(scheme))
            HStack {
                Button("Add", action: add)
                    .buttonStyle(CountButtonStyle(prominent: true))
                    .disabled(store.events.count >= EventFile.maximumCount)
                Button("Update", action: update)
                    .buttonStyle(CountButtonStyle())
                    .disabled(selectedID == nil)
                Spacer()
            }
            if let message {
                Text(message)
                    .font(.system(size: 12))
                    .foregroundStyle(.red)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var menuSection: some View {
        @Bindable var store = store
        return VStack(alignment: .leading, spacing: 4) {
            SectionLabel(title: "Menu bar")
            Toggle("Show icon", isOn: $store.showIcon)
                .toggleStyle(.switch)
                .tint(CountTheme.foreground(scheme))
            Toggle("Show event name", isOn: $store.showTitle)
                .toggleStyle(.switch)
                .tint(CountTheme.foreground(scheme))
        }
    }

    private var aboutSection: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(nsImage: MenuBarIcon.image)
                .renderingMode(.template)
                .resizable()
                .frame(width: 22, height: 22)
                .foregroundStyle(CountTheme.foreground(scheme))
            VStack(alignment: .leading, spacing: 3) {
                SectionLabel(title: "About")
                Text("CountCount")
                    .font(CountTheme.text(16, weight: .medium))
                Text("Version \(version)")
                    .font(.system(size: 12))
                    .foregroundStyle(CountTheme.muted(scheme))
                Text("Counts the days until or since a date, in the menu bar.")
                    .font(.system(size: 12))
                    .foregroundStyle(CountTheme.muted(scheme))
                    .fixedSize(horizontal: false, vertical: true)
                Text(copyright)
                    .font(.system(size: 11))
                    .foregroundStyle(CountTheme.muted(scheme))
            }
        }
    }

    private var version: String {
        let value = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        return (value?.isEmpty == false) ? value! : "1.0"
    }

    private var copyright: String {
        let value = Bundle.main.object(forInfoDictionaryKey: "NSHumanReadableCopyright") as? String
        return (value?.isEmpty == false) ? value! : "Copyright (C) 2026 CountCount"
    }

    private func select(_ event: CountEvent) {
        selectedID = event.id
        draftTitle = event.title
        draftDate = EventMath.date(from: event.date) ?? Date()
        message = nil
    }

    private func draftedEvent(id: String) -> CountEvent? {
        let parts = EventMath.calendar().dateComponents([.year, .month, .day], from: draftDate)
        guard let year = parts.year, let month = parts.month, let day = parts.day else { return nil }
        let event = CountEvent(id: id, title: draftTitle, year: year, month: month, day: day)
        guard EventMath.isValid(event.date) else { return nil }
        return event
    }

    private func add() {
        guard let event = draftedEvent(id: UUID().uuidString) else {
            message = "Choose a valid date."
            return
        }
        var next = store.events
        next.append(event)
        guard store.replace(with: next) else {
            message = "Couldn't save. Check the available disk space."
            return
        }
        draftTitle = ""
        selectedID = nil
        message = nil
    }

    private func update() {
        guard let selectedID, let event = draftedEvent(id: selectedID) else { return }
        var next = store.events
        guard let index = next.firstIndex(where: { $0.id == selectedID }) else { return }
        next[index] = event
        guard store.replace(with: next) else {
            message = "Couldn't save. Check the available disk space."
            return
        }
        message = nil
    }

    private func move(_ index: Int, by offset: Int) {
        let destination = index + offset
        guard store.events.indices.contains(destination) else { return }
        var next = store.events
        next.swapAt(index, destination)
        guard store.replace(with: next) else {
            message = "Couldn't save. Check the available disk space."
            return
        }
        message = nil
    }

    private func remove(_ id: String) {
        let next = store.events.filter { $0.id != id }
        guard store.replace(with: next) else {
            message = "Couldn't save. Check the available disk space."
            return
        }
        if selectedID == id {
            selectedID = nil
        }
        message = nil
    }
}
