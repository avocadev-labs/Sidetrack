import AppKit

/// The menus shown while the window is open; without them copy, paste and the window shortcuts do nothing.
@MainActor
enum MainMenu {
  static func make(reload: Selector, toggleOpensOnConnect: Selector, target: AnyObject) -> NSMenu {
    let main = NSMenu()
    let app = add(
      "SIDETRACK", to: main, [("Quit SIDETRACK", #selector(NSApplication.terminate), "q")])
    let opens = NSMenuItem(
      title: "Open When the Pi Connects", action: toggleOpensOnConnect, keyEquivalent: "")
    opens.target = target
    opens.state = Settings.opensOnConnect ? .on : .off
    app.insertItem(opens, at: 0)
    app.insertItem(.separator(), at: 1)
    add(
      "Edit", to: main,
      [
        ("Cut", #selector(NSText.cut), "x"), ("Copy", #selector(NSText.copy(_:)), "c"),
        ("Paste", #selector(NSText.paste), "v"),
        ("Select All", #selector(NSText.selectAll), "a"),
      ])
    add("View", to: main, [("Reload", reload, "r")], target: target)
    add(
      "Window", to: main,
      [
        ("Minimize", #selector(NSWindow.performMiniaturize), "m"),
        ("Close", #selector(NSWindow.performClose), "w"),
      ])
    return main
  }

  @discardableResult
  private static func add(
    _ title: String, to main: NSMenu, _ items: [(String, Selector, String)],
    target: AnyObject? = nil
  ) -> NSMenu {
    let menu = NSMenu(title: title)
    for (name, action, key) in items {
      menu.addItem(withTitle: name, action: action, keyEquivalent: key).target = target
    }
    main.addItem(withTitle: title, action: nil, keyEquivalent: "").submenu = menu
    return menu
  }
}
