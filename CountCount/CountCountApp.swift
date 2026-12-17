import AppKit
import SwiftUI

@MainActor
final class SettingsPresenter {
    static let shared = SettingsPresenter()
    private var store: EventStore?
    private var controller: NSWindowController?

    func attach(_ store: EventStore) {
        self.store = store
    }

    func show() {
        guard let store else { return }
        if controller == nil {
            let host = NSHostingController(rootView: SettingsView().environment(store))
            let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 468, height: 760),
                                  styleMask: [.titled, .closable, .miniaturizable],
                                  backing: .buffered,
                                  defer: false)
            window.contentViewController = host
            window.title = "Settings"
            window.titlebarAppearsTransparent = true
            window.backgroundColor = NSColor(name: nil) { appearance in
                let dark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                return dark
                    ? NSColor(srgbRed: 0.125, green: 0.129, blue: 0.141, alpha: 1)
                    : NSColor(srgbRed: 1, green: 1, blue: 1, alpha: 1)
            }
            window.isReleasedWhenClosed = false
            window.hidesOnDeactivate = false
            window.level = .floating
            window.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
            window.center()
            controller = NSWindowController(window: window)
        }
        NSApp.activate(ignoringOtherApps: true)
        controller?.showWindow(nil)
        controller?.window?.orderFrontRegardless()
        controller?.window?.makeKeyAndOrderFront(nil)
    }
}

@main
struct CountCountApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var store: EventStore

    init() {
        let store = EventStore()
        _store = State(initialValue: store)
        SettingsPresenter.shared.attach(store)
    }

    var body: some Scene {
        MenuBarExtra {
            PopoverView()
                .environment(store)
        } label: {
            MenuLabel()
                .environment(store)
        }
        .menuBarExtraStyle(.window)
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button("About CountCount") { SettingsPresenter.shared.show() }
            }
            CommandGroup(replacing: .appSettings) {
                Button("Settings") { SettingsPresenter.shared.show() }
                    .keyboardShortcut(",", modifiers: .command)
            }
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    @objc func openSettings(_ sender: Any?) {
        Task { @MainActor in
            SettingsPresenter.shared.show()
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }
}
