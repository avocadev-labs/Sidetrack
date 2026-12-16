# Decisions

- 2026-12-16: Separate from Sidecar.app, which belongs to the Analog Rytm and has its own address.
- 2026-12-16: The Pi counts as connected when `sidetrack.local` answers `/api/state`, not when a cable appears: it
  works on a direct cable and through a router, and the page is sure to load. Three missed checks mean it is gone.
- 2026-12-16: The app adds itself to the login items once, so switching that off in System Settings sticks.
- 2026-12-16: A closed window unloads the page, so it puts no load on the Pi while it plays.
- 2026-12-16: No menu bar item (asked by the user after trying it). The window opens on connect, from the SIDETRACK key
  in Octatrack.app (`--open-window`), or by opening the app again.
