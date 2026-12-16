import AppKit

/// The menus shown while the window is open; without them copy, paste and the window shortcuts do nothing.
@MainActor
enum MainMenu {
  static func make(reload: Selector, target: AnyObject) -> NSMenu {
    let main = NSMenu()
    add("SIDETRACK", to: main, [("Quit SIDETRACK", #selector(NSApplication.terminate), "q")])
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

  private static func add(
    _ title: String, to main: NSMenu, _ items: [(String, Selector, String)],
    target: AnyObject? = nil
  ) {
    let menu = NSMenu(title: title)
    for (name, action, key) in items {
      menu.addItem(withTitle: name, action: action, keyEquivalent: key).target = target
    }
    main.addItem(withTitle: title, action: nil, keyEquivalent: "").submenu = menu
  }
}
