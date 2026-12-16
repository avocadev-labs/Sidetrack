import AppKit

/// The window: one line about the Pi, and below it the Pi's page or what to check when it is gone.
@MainActor
final class MainWindow: NSObject, NSWindowDelegate {
  private static let amber = NSColor(red: 0.96, green: 0.65, blue: 0.14, alpha: 1)

  private let window = NSWindow(
    contentRect: NSRect(x: 0, y: 0, width: 1100, height: 760),
    styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
  private let page = PiPage()
  private let connected = NSTextField(labelWithString: "Connected")
  private let model = NSTextField(labelWithString: "")
  private let sound = NSTextField(labelWithString: "")
  private let connectedView = NSStackView()
  private let missingView = NSStackView()
  private var status: PiStatus?

  var isOpen: Bool { window.isVisible || window.isMiniaturized }

  override init() {
    super.init()
    window.title = "SIDETRACK"
    window.appearance = NSAppearance(named: .darkAqua)
    window.isReleasedWhenClosed = false
    window.minSize = NSSize(width: 640, height: 420)
    window.delegate = self
    buildConnectedView()
    buildMissingView()
    let content = NSView()
    for view in [connectedView, missingView] { fill(content, with: view) }
    window.contentView = content
    window.center()
    window.setFrameAutosaveName("SidetrackMain")
    showStatus()
  }

  func open() {
    if !isOpen && status != nil { page.load() }
    NSApp.setActivationPolicy(.regular)
    window.deminiaturize(nil)
    window.makeKeyAndOrderFront(nil)
    NSApp.activate()
  }

  func reload() { if status != nil { page.load() } }

  /// - Parameter newStatus: the Pi's status, or nil while it is not connected.
  func show(_ newStatus: PiStatus?) {
    let came = status == nil && newStatus != nil
    let left = status != nil && newStatus == nil
    status = newStatus
    showStatus()
    if came && isOpen { page.load() }
    if left { page.unload() }
  }

  func windowWillClose(_ notification: Notification) {
    page.unload()
    NSApp.setActivationPolicy(.accessory)
  }

  private func showStatus() {
    connectedView.isHidden = status == nil
    missingView.isHidden = status != nil
    model.stringValue = status?.model ?? ""
    switch status?.sound {
    case .ready: sound.stringValue = "Sound output ready"
    case .noOutput: sound.stringValue = "No sound output: plug an audio interface into the Pi"
    case .unknown: sound.stringValue = "The Pi has not reported its sound output yet"
    case nil: sound.stringValue = ""
    }
  }

  private func buildConnectedView() {
    connected.textColor = Self.amber
    connected.font = .boldSystemFont(ofSize: 13)
    sound.lineBreakMode = .byTruncatingTail
    sound.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    let line = NSStackView(views: [connected, model, sound])
    line.spacing = 18
    line.edgeInsets = NSEdgeInsets(top: 9, left: 14, bottom: 9, right: 14)
    line.setHuggingPriority(.required, for: .vertical)
    connectedView.orientation = .vertical
    connectedView.alignment = .leading
    connectedView.spacing = 0
    connectedView.setViews([line, page.view], in: .top)
    page.view.widthAnchor.constraint(equalTo: connectedView.widthAnchor).isActive = true
  }

  private func buildMissingView() {
    let title = NSTextField(labelWithString: "The Pi is not connected")
    title.font = .boldSystemFont(ofSize: 22)
    let help = NSTextField(
      wrappingLabelWithString:
        "Check its power and its network cable. This window comes back by itself.")
    missingView.orientation = .vertical
    missingView.alignment = .leading
    missingView.edgeInsets = NSEdgeInsets(top: 72, left: 36, bottom: 36, right: 36)
    missingView.setViews([title, help], in: .top)
  }

  private func fill(_ parent: NSView, with child: NSView) {
    child.translatesAutoresizingMaskIntoConstraints = false
    parent.addSubview(child)
    NSLayoutConstraint.activate([
      child.topAnchor.constraint(equalTo: parent.topAnchor),
      child.bottomAnchor.constraint(equalTo: parent.bottomAnchor),
      child.leadingAnchor.constraint(equalTo: parent.leadingAnchor),
      child.trailingAnchor.constraint(equalTo: parent.trailingAnchor),
    ])
  }
}
