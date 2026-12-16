import AppKit
import WebKit

/// The Pi's own web page, with the dialogs and file pickers a browser would give it.
@MainActor
final class PiPage: NSObject, WKUIDelegate, WKNavigationDelegate {
  private static let retryDelay = Duration.seconds(3)

  let view = WKWebView(frame: .zero)
  private var wanted = false
  private var retry: Task<Void, Never>?

  override init() {
    super.init()
    view.uiDelegate = self
    view.navigationDelegate = self
  }

  func load() {
    wanted = true
    retry?.cancel()
    view.load(
      URLRequest(
        url: PiAddress.page, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 8))
  }

  /// Leaves the page, so a closed window puts no load on the Pi.
  func unload() {
    wanted = false
    retry?.cancel()
    view.loadHTMLString("", baseURL: nil)
  }

  func webView(
    _ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!,
    withError error: any Error
  ) {
    // A newer load replacing this one is not a failure.
    if (error as? URLError)?.code != .cancelled { loadAgainSoon() }
  }

  func webViewWebContentProcessDidTerminate(_ webView: WKWebView) { loadAgainSoon() }

  /// The Pi can answer status checks a moment before it can serve its page; a blank window would stay blank.
  private func loadAgainSoon() {
    guard wanted else { return }
    retry?.cancel()
    retry = Task { [weak self] in
      try? await Task.sleep(for: Self.retryDelay)
      guard !Task.isCancelled else { return }
      self?.load()
    }
  }

  func webView(
    _ webView: WKWebView, decidePolicyFor action: WKNavigationAction
  ) async -> WKNavigationActionPolicy {
    guard let url = action.request.url, action.navigationType == .linkActivated,
      !PiAddress.isPi(url)
    else { return .allow }
    NSWorkspace.shared.open(url)
    return .cancel
  }

  func webView(
    _ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String,
    initiatedByFrame frame: WKFrameInfo
  ) async {
    _ = ask(message, buttons: ["OK"])
  }

  func webView(
    _ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String,
    initiatedByFrame frame: WKFrameInfo
  ) async -> Bool {
    ask(message, buttons: ["OK", "Cancel"])
  }

  func webView(
    _ webView: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String,
    defaultText: String?, initiatedByFrame frame: WKFrameInfo
  ) async -> String? {
    let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 280, height: 24))
    field.stringValue = defaultText ?? ""
    return ask(prompt, buttons: ["OK", "Cancel"], field: field) ? field.stringValue : nil
  }

  func webView(
    _ webView: WKWebView, runOpenPanelWith parameters: WKOpenPanelParameters,
    initiatedByFrame frame: WKFrameInfo
  ) async -> [URL]? {
    let panel = NSOpenPanel()
    panel.allowsMultipleSelection = parameters.allowsMultipleSelection
    panel.canChooseDirectories = parameters.allowsDirectories
    return panel.runModal() == .OK ? panel.urls : nil
  }

  private func ask(_ message: String, buttons: [String], field: NSTextField? = nil) -> Bool {
    let alert = NSAlert()
    alert.messageText = message
    alert.accessoryView = field
    for title in buttons { alert.addButton(withTitle: title) }
    return alert.runModal() == .alertFirstButtonReturn
  }
}
