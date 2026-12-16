import Foundation
import ServiceManagement

/// The app's few saved choices.
@MainActor
enum Settings {
  private static let opensOnConnectKey = "opensOnConnect"
  private static let loginItemKey = "didAddLoginItem"

  static var opensOnConnect: Bool {
    get { UserDefaults.standard.object(forKey: opensOnConnectKey) as? Bool ?? true }
    set { UserDefaults.standard.set(newValue, forKey: opensOnConnectKey) }
  }

  /// Starts the app at login from its first run on. Only once, so turning it off in System Settings sticks,
  /// and only for the installed copy, never for one in a build folder.
  static func addLoginItemOnce() {
    guard Bundle.main.bundlePath.hasPrefix("/Applications/"),
      !UserDefaults.standard.bool(forKey: loginItemKey)
    else { return }
    do {
      try SMAppService.mainApp.register()
      UserDefaults.standard.set(true, forKey: loginItemKey)
    } catch {
      NSLog("SIDETRACK could not be added to the login items: \(error.localizedDescription)")
    }
  }
}
