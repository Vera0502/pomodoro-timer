import AppKit
import SwiftUI

final class MenuBarController: ObservableObject {
    static let shared = MenuBarController()

    private var statusItem: NSStatusItem!
    private var popover: NSPopover?

    private let tomatoRed = NSColor(red: 0.98, green: 0.32, blue: 0.32, alpha: 1.0)
    private let mintGreen = NSColor(red: 0.35, green: 0.85, blue: 0.55, alpha: 1.0)

    private init() {}

    func setup() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            button.title = ""
            button.action = #selector(togglePopover)
            button.target = self
        }
    }

    func updateTitle(text: String, isWork: Bool, status: TimerStatus) {
        if let button = statusItem.button {
            let displayText: String
            if text.isEmpty || status == .idle {
                displayText = ""
            } else if status == .paused {
                displayText = "  \(text)"
            } else {
                displayText = " \(text)"
            }

            button.attributedTitle = NSAttributedString(
                string: displayText,
                attributes: [
                    .font: NSFont.monospacedDigitSystemFont(ofSize: NSFont.smallSystemFontSize, weight: .medium),
                    .foregroundColor: isWork ? tomatoRed : mintGreen
                ]
            )
        }
    }

    func showPopover() {
        guard let button = statusItem.button else { return }

        if popover == nil {
            popover = NSPopover()
            popover?.contentSize = NSSize(width: 200, height: 80)
            popover?.behavior = .transient
            popover?.contentViewController = NSHostingController(
                rootView: MenuBarPopoverView()
            )
        }

        popover?.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
    }

    @objc private func togglePopover() {
        if let popover = popover, popover.isShown {
            popover.performClose(nil)
        } else {
            showPopover()
        }
    }
}

struct MenuBarPopoverView: View {
    private let tomatoRed = Color(red: 0.98, green: 0.32, blue: 0.32)

    var body: some View {
        VStack(spacing: 8) {
            Text("Pomodoro Timer")
                .font(.headline)
                .foregroundColor(tomatoRed)
            Text("Use the timer tab to start a session")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(16)
        .frame(width: 200)
    }
}
