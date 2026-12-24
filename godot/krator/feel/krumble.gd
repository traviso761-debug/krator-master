## RUMBLE (2026-12-22): pad vibration by named event, a thin wrapper on Input.start_joy_vibration. Nothing happens unless a
## pad is plugged in and was the device used last (KInput.note), and the player's intensity setting is above 0.
##   KRumble.play("hit")                 # a blow landed on the player
##   KRumble.play("land", 0.6)           # scaled 0..1 (how hard)
##   KRumble.play("thunder", KCamFeel.falloff(dist, 3000.0))
##   KRumble.stop()
## KRumble.intensity (the player's setting, KInput "rumble") scales every event; 0 is off.
class_name KRumble
extends RefCounted

const KInput := preload("res://krator/interact/kinput.gd")

## event -> [weak motor 0..1, strong motor 0..1, seconds]
const EVENTS := {
	"hit": [0.55, 0.85, 0.16],
	"block": [0.65, 0.30, 0.10],
	"land": [0.30, 0.55, 0.12],
	"thunder": [0.20, 0.70, 0.60],
	"cart_rut": [0.45, 0.20, 0.08],
	"footfall": [0.10, 0.50, 0.14],     # a giant's or a mech's step near by
	"blast": [0.80, 1.00, 0.35],
}

static var intensity := 1.0     # accessibility / preference: 0 = off
static var plays := 0           # how many vibrations were started (tests and the debug overlay read it)


## the motor strengths and time for an event: Vector3(weak, strong, seconds); zero for an unknown event, a scale or an
## intensity of 0 (pure)
static func strengths(event: String, scale: float = 1.0, level: float = 1.0) -> Vector3:
	if not EVENTS.has(event):
		return Vector3.ZERO
	var e: Array = EVENTS[event]
	var k := clampf(scale, 0.0, 1.0) * clampf(level, 0.0, 1.0)
	if k <= 0.0:
		return Vector3.ZERO
	return Vector3(clampf(float(e[0]) * k, 0.0, 1.0), clampf(float(e[1]) * k, 0.0, 1.0), float(e[2]))


## the pad to shake: the first connected one, or -1 when the pad is not the device in use
static func device() -> int:
	if not KInput.pad_active():
		return -1
	var pads := Input.get_connected_joypads()
	return int(pads[0]) if pads.size() > 0 else -1


## start the event's vibration; false (and nothing done) with no active pad, an unknown event or a zero strength
static func play(event: String, scale: float = 1.0) -> bool:
	var s := strengths(event, scale, intensity)
	if s.z <= 0.0 or (s.x <= 0.0 and s.y <= 0.0):
		return false
	var d := device()
	if d < 0:
		return false
	Input.start_joy_vibration(d, s.x, s.y, s.z)
	plays += 1
	return true


static func stop() -> void:
	for d: int in Input.get_connected_joypads():
		Input.stop_joy_vibration(d)
