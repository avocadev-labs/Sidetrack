# SIDETRACK for Mac

Menu bar app (Swift, no Xcode project) that opens the SIDETRACK Pi's web page when the Pi connects.

| Task | Command |
|---|---|
| Gate (lint, tests, build) | `./scripts/check.sh` |
| Tests only | `./build.sh --test` |
| Install on this Mac | `./build.sh --install` |
| Land a branch | `./scripts/land.sh <branch>` |

- `Sources/Core`: reading the Pi's state, deciding connected or not. No UI imports; the tests compile it directly.
- `Sources/App`: `PiMonitor` polls, `MainWindow`, `PiPage` and `StatusMenu` show.
- The page itself belongs to the Pi (`octatrack-sidecar`, `sidetrack-web`); change it there, not here.
- The app only reads `/api/state`; it never changes the Pi by itself.
