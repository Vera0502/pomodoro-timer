import SwiftUI
import AppKit

@main
struct PomodoroTimerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var timerVM = TimerViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView(timerVM: timerVM)
                .frame(minWidth: 380, minHeight: 520)
                .onAppear {
                    NotificationService.shared.requestPermission()
                }
        }
        .windowStyle(.hiddenTitleBar)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        MenuBarController.shared.setup()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return false
    }
}
