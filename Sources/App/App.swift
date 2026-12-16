import AppKit

@main
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
  private let monitor = PiMonitor()
  private let window = MainWindow()
  private lazy var statusMenu = StatusMenu { [weak self] in self?.window.open() }

  static func main() {
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    app.setActivationPolicy(.accessory)
    withExtendedLifetime(delegate) { app.run() }
  }

  func applicationDidFinishLaunching(_ notification: Notification) {
    NSApp.mainMenu = MainMenu.make(reload: #selector(reload), target: self)
    statusMenu.show(nil)
    Settings.addLoginItemOnce()
    monitor.onUpdate = { [weak self] in self?.update(after: $0) }
    monitor.start()
  }

  /// Opening the app again, while it waits in the menu bar, shows its window.
  func applicationShouldHandleReopen(_ app: NSApplication, hasVisibleWindows: Bool) -> Bool {
    window.open()
    return false
  }

  private func update(after change: ConnectionTracker.Change?) {
    window.show(monitor.status)
    statusMenu.show(monitor.status)
    if change == .connected && Settings.opensOnConnect { window.open() }
  }

  @objc private func reload() { window.reload() }
}
