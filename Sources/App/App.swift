import AppKit

@main
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
  /// Sent by the SIDETRACK key in Octatrack.app, so the window shows even while the Pi is missing.
  private static let openWindowArgument = "--open-window"

  private let monitor = PiMonitor()
  private let window = MainWindow()

  static func main() {
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    app.setActivationPolicy(.accessory)
    withExtendedLifetime(delegate) { app.run() }
  }

  func applicationDidFinishLaunching(_ notification: Notification) {
    NSApp.mainMenu = MainMenu.make(
      reload: #selector(reload), toggleOpensOnConnect: #selector(toggleOpensOnConnect(_:)),
      target: self)
    Settings.addLoginItemOnce()
    monitor.onUpdate = { [weak self] in self?.update(after: $0) }
    monitor.start()
    if CommandLine.arguments.contains(Self.openWindowArgument) { window.open() }
  }

  /// Opening the app again, while it waits out of sight, shows its window.
  func applicationShouldHandleReopen(_ app: NSApplication, hasVisibleWindows: Bool) -> Bool {
    window.open()
    return false
  }

  private func update(after change: ConnectionTracker.Change?) {
    window.show(monitor.status)
    if change == .connected && Settings.opensOnConnect { window.open() }
  }

  @objc private func reload() { window.reload() }

  @objc private func toggleOpensOnConnect(_ sender: NSMenuItem) {
    Settings.opensOnConnect.toggle()
    sender.state = Settings.opensOnConnect ? .on : .off
  }
}
