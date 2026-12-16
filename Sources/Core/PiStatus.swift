import Foundation

/// What the window's top line needs from the Pi's `/api/state` answer.
struct PiStatus: Equatable, Sendable {
  enum Sound: Equatable, Sendable {
    case ready
    case noOutput
    /// The Pi answered without saying anything about audio (its sound engine may be starting).
    case unknown
  }

  let model: String
  let sound: Sound

  /// Reads an `/api/state` answer.
  /// - Parameter data: the JSON body.
  /// - Returns: the status, or nil when the answer is not from a SIDETRACK Pi.
  static func decode(_ data: Data) -> PiStatus? {
    guard let state = try? JSONDecoder().decode(State.self, from: data),
      state.dev != nil || state.system != nil
    else { return nil }
    let model = state.dev?.model ?? state.system?.model ?? "Raspberry Pi"
    guard let isOpen = state.dev?.audio?.open else {
      return PiStatus(model: model, sound: .unknown)
    }
    return PiStatus(model: model, sound: isOpen ? .ready : .noOutput)
  }

  private struct State: Decodable {
    let dev: Dev?
    let system: System?
  }
  private struct Dev: Decodable {
    let model: String?
    let audio: Audio?
  }
  private struct Audio: Decodable { let open: Bool? }
  private struct System: Decodable { let model: String? }
}
