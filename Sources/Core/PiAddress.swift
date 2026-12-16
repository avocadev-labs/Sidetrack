import Foundation

/// Where the Pi is found, on a direct cable or through a router.
enum PiAddress {
  static let host = "sidetrack.local"
  static let page = URL(string: "http://\(host)/")!
  static let state = URL(string: "http://\(host)/api/state")!

  /// Whether a link stays in the app's window; anything else opens in the browser.
  static func isPi(_ url: URL) -> Bool { url.host()?.lowercased() == host }
}
