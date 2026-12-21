## LOCKS, KEYS AND LOCKPICKING (2026-12-17): a lock is a plain record {id, locked, key, difficulty}; its key is an item
## ("key:<lock id>" unless it names another), held in the KInventory that tries it; a lockpick is the item "lockpick".
## Picking is a model, not a scene: KLock.Pick holds the pin's sweet spot (an angle, seeded from the lock's id, so a lock
## keeps its secret between tries and saves), a width that narrows with the lock's difficulty and widens with the picker's
## skill, and the turn's progress and the pick's stress; the host's HUD feeds it the pick's angle and whether the cylinder
## is being turned, and takes "open", "turning", "stuck" or "broke" back (a broken pick is one "lockpick" less).
##   var L := KLock.make("door:inn_back", "", 40.0)
##   if not KLock.try_key(L, inv): var P := KLock.Pick.new(L, skill); P.step(angle, turning, dt)
## The ideas are Cogito's lock and lockpick interactions (MIT, (c) 2023 Phazorknight; THIRD_PARTY_NOTICES.md); no code
## of it is here. Plain data and pure functions but for the inventory the key and the picks are in.
class_name KLock
extends RefCounted

const KItems := preload("res://krator/items/kitems.gd")
const PICK_ITEM := "lockpick"


## the items locks use, registered once (a pick and a key weigh what a bent iron pin and a door key weigh)
static func register_items() -> void:
	if not KItems.has_item(PICK_ITEM):
		KItems.register(PICK_ITEM, {"n": "lockpick", "kg": 0.012, "mat": "iron", "cat": "tool", "stack": 20})


static func make(id: String, key: String = "", difficulty: float = 30.0, locked: bool = true) -> Dictionary:
	return {"id": id, "locked": locked, "key": key if key != "" else "key:" + id, "difficulty": clampf(difficulty, 0.0, 100.0)}


## a lock's key as an item (registered on first use)
static func key_item(L: Dictionary) -> String:
	var k := str(L.get("key", ""))
	if k != "" and not KItems.has_item(k):
		KItems.register(k, {"n": "key", "kg": 0.035, "mat": "iron", "cat": "tool", "stack": 1})
	return k


## the key in the inventory opens it (and stays there); false when there is none or the lock is open
static func try_key(L: Dictionary, inv: Object) -> bool:
	if not bool(L.get("locked", false)) or inv == null:
		return false
	if int(inv.call("count", key_item(L))) > 0:
		L["locked"] = false
		return true
	return false


static func lock(L: Dictionary) -> void:
	L["locked"] = true


static func has_pick(inv: Object) -> bool:
	return inv != null and int(inv.call("count", PICK_ITEM)) > 0


class Pick extends RefCounted:
	const TURN_S := 1.4          # seconds of turning at the sweet spot to open it
	const BREAK_S := 1.1         # seconds of forcing it wholly off the spot to break a pick
	var lock: Dictionary
	var sweet := 0.0             # degrees, -90..90
	var width := 10.0            # degrees either side where the cylinder turns freely
	var progress := 0.0          # 0..1: the cylinder turned
	var stress := 0.0            # 0..1: the pick's
	var broken := 0

	func _init(p_lock: Dictionary, skill: float = 30.0) -> void:
		lock = p_lock
		# the secret: a hash of the lock's id, so it is the same on every try and after a load
		var h := hash(str(p_lock.get("id", "")) + "|pin")
		sweet = float(h % 1801) / 10.0 - 90.0
		var diff := float(p_lock.get("difficulty", 30.0))
		width = clampf(18.0 - 0.14 * diff + 0.08 * clampf(skill, 0.0, 100.0), 2.0, 22.0)

	## how freely the cylinder turns at this angle: 1 within the width, 0 at four widths off
	func feel(angle: float) -> float:
		var off := absf(angle - sweet)
		return 1.0 - smoothstep(width, 4.0 * width, off)

	## one step: the pick at `angle`, the cylinder turned or let go. "open", "turning", "stuck" (turned off the spot: the
	## cylinder stops where the pick lets it, and the pick bends), "broke" (a pick lost; the host takes one "lockpick")
	func step(angle: float, turning: bool, dt: float) -> String:
		if not bool(lock.get("locked", false)):
			return "open"
		if not turning:
			progress = maxf(0.0, progress - dt * 2.0)
			stress = maxf(0.0, stress - dt * 0.5)
			return "turning" if progress > 0.0 else "stuck"
		var f := feel(angle)
		var cap := f   # how far the cylinder goes at this angle
		if progress < cap:
			progress = minf(cap, progress + dt / TURN_S)
		if f >= 0.999 and progress >= 0.999:
			lock["locked"] = false
			return "open"
		if progress >= cap - 1e-4 and f < 0.999:
			stress += dt * (1.0 - f) / BREAK_S
			if stress >= 1.0:
				stress = 0.0
				progress = 0.0
				broken += 1
				return "broke"
			return "stuck"
		return "turning"
