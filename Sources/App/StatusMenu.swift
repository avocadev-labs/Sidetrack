import AppKit

/// The menu bar item: a dot that fills in while the Pi is connected, and a short menu.
@MainActor
final class StatusMenu: NSObject {
  private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
  private let statusLine = NSMenuItem(title: "", action: nil, keyEquivalent: "")
  private let openOnConnect = NSMenuItem(
    title: "Open when the Pi connects", action: #selector(toggleOpenOnConnect), keyEquivalent: "")
  private let openWindow: () -> Void

  /// - Parameter openWindow: called when "Open SIDETRACK" is chosen.
  init(openWindow: @escaping () -> Void) {
    self.openWindow = openWindow
    super.init()
    let open = NSMenuItem(title: "Open SIDETRACK", action: #selector(open), keyEquivalent: "")
    let quit = NSMenuItem(
      title: "Quit", action: #selector(NSApplication.terminate), keyEquivalent: "q")
    open.target = self
    openOnConnect.target = self
    let menu = NSMenu()
    menu.items = [statusLine, .separator(), open, openOnConnect, .separator(), quit]
    item.menu = menu
    item.button?.title = " SIDETRACK"
    item.button?.imagePosition = .imageLeading
    show(nil)
  }

  func show(_ status: PiStatus?) {
    let name = status == nil ? "circle" : "circle.fill"
    let line = status.map { "Connected: \($0.model)" } ?? "Waiting for the Pi"
    let size = NSImage.SymbolConfiguration(pointSize: 9, weight: .bold)
    item.button?.image = NSImage(systemSymbolName: name, accessibilityDescription: line)?
      .withSymbolConfiguration(size)
    statusLine.title = line
    openOnConnect.state = Settings.opensOnConnect ? .on : .off
  }

  @objc private func open() { openWindow() }

  @objc private func toggleOpenOnConnect() {
    Settings.opensOnConnect.toggle()
    openOnConnect.state = Settings.opensOnConnect ? .on : .off
  }
}
