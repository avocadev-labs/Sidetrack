/// Turns single checks of the Pi into "connected" and "disconnected", so one lost answer changes nothing.
struct ConnectionTracker {
  enum Change: Equatable { case connected, disconnected }

  /// Missed checks in a row before the Pi counts as gone.
  static let allowedMisses = 3

  private(set) var status: PiStatus?
  private var misses = 0

  /// Records one check.
  /// - Parameter answer: what the Pi said, or nil when it did not answer.
  /// - Returns: the change this check caused, if any.
  mutating func record(_ answer: PiStatus?) -> Change? {
    guard let answer else {
      misses += 1
      guard status != nil, misses >= Self.allowedMisses else { return nil }
      status = nil
      return .disconnected
    }
    misses = 0
    let wasConnected = status != nil
    status = answer
    return wasConnected ? nil : .connected
  }
}
