import Foundation

var passed = 0
var failed = 0
@MainActor func check(_ name: String, _ condition: Bool) {
  if condition { passed += 1 } else { failed += 1 }
  if !condition { print("FAIL \(name)") }
}
func decode(_ json: String) -> PiStatus? { PiStatus.decode(Data(json.utf8)) }

let noSound =
  #"{"dev":{"model":"Raspberry Pi 4B","audio":{"open":false,"error":"busy"}},"system":{}}"#
check("no output", decode(noSound) == PiStatus(model: "Raspberry Pi 4B", sound: .noOutput))
check(
  "ready",
  decode(#"{"dev":{"model":"Raspberry Pi 5","audio":{"open":true}}}"#)
    == PiStatus(model: "Raspberry Pi 5", sound: .ready))
check(
  "engine not running",
  decode(#"{"dev":null,"system":{"model":"Pi"}}"#) == PiStatus(model: "Pi", sound: .unknown))
check("no audio block", decode(#"{"dev":{}}"#)?.sound == .unknown)
check("another device's JSON", decode(#"{"hello":1}"#) == nil)
check("not JSON", decode("<html>") == nil)

let pi = PiStatus(model: "Pi", sound: .ready)
var tracker = ConnectionTracker()
check("waiting stays waiting", tracker.record(nil) == nil && tracker.status == nil)
check("first answer connects", tracker.record(pi) == .connected)
check("next answer is no change", tracker.record(pi) == nil)
check("one miss is tolerated", tracker.record(nil) == nil && tracker.status == pi)
check("two misses are tolerated", tracker.record(nil) == nil)
check("an answer clears the misses", tracker.record(pi) == nil)
check("misses count from zero", tracker.record(nil) == nil && tracker.record(nil) == nil)
check("third miss disconnects", tracker.record(nil) == .disconnected && tracker.status == nil)
check("disconnects once", tracker.record(nil) == nil)
check("connects again", tracker.record(pi) == .connected)
let muted = PiStatus(model: "Pi", sound: .noOutput)
check("sound change is kept", tracker.record(muted) == nil && tracker.status == muted)

check("own page stays", PiAddress.isPi(URL(string: "http://SIDETRACK.local/x")!))
check("other sites leave", !PiAddress.isPi(URL(string: "https://example.com/sidetrack.local")!))

print("\(passed) passed, \(failed) failed")
exit(failed == 0 ? 0 : 1)
