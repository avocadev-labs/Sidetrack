# SIDETRACK for Mac

Opens the SIDETRACK Pi's page by itself when the Pi is connected.

It is a small background app (Swift, no Xcode project). It only reads the Pi's `/api/state` and
never changes the Pi. The page itself belongs to the Pi and lives in `octatrack-sidecar`.

## Build and install

| Task | Command |
|---|---|
| Gate (lint, tests, build) | `./scripts/check.sh` |
| Tests only | `./build.sh --test` |
| Install on this Mac | `./build.sh --install` |

Requires macOS 14 or later on Apple Silicon. Releases go out through Avocado Sync
(`avocado.json`).

## Where things are

- `Sources/Core`: reads the Pi's state and decides whether it is connected. No UI code.
- `Sources/App`: polling, the main window and the page view.
- `Tests/`: tests for `Sources/Core`.
