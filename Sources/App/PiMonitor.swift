import Foundation

/// Asks the Pi how it is every few seconds and reports when it comes and goes.
@MainActor
final class PiMonitor {
  private static let interval = Duration.seconds(4)
  private static let timeout: TimeInterval = 3

  /// Called after every check that changed something worth showing.
  var onUpdate: (ConnectionTracker.Change?) -> Void = { _ in }
  var status: PiStatus? { tracker.status }

  private var tracker = ConnectionTracker()
  private var loop: Task<Void, Never>?
  private let session: URLSession = {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.timeoutIntervalForRequest = timeout
    configuration.timeoutIntervalForResource = timeout
    configuration.waitsForConnectivity = false
    return URLSession(configuration: configuration)
  }()

  func start() {
    loop = Task { [weak self] in
      while !Task.isCancelled {
        await self?.check()
        try? await Task.sleep(for: Self.interval)
      }
    }
  }

  private func check() async {
    let before = tracker.status
    let change = tracker.record(await fetch())
    if change != nil || tracker.status != before { onUpdate(change) }
  }

  private func fetch() async -> PiStatus? {
    guard let (data, response) = try? await session.data(from: PiAddress.state),
      (response as? HTTPURLResponse)?.statusCode == 200
    else { return nil }
    return PiStatus.decode(data)
  }
}
