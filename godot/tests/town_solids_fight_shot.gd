extends SceneTree
## A picture of a fight among Esper's houses with the town's solids given to it (krator/combat/ktown_solids.gd), on a GPU lane:
##   TOWN_SOLIDS_OUT=<stem> <godot> --path godot --resolution 1600x900 --script res://tests/town_solids_fight_shot.gd
## Esper drawn; two sisters and a raider (krator/party: KParty, KPartyCombat) stood by one of its houses, the raider
## routed with his back to its wall and the sisters before him. <stem>-flee.png as he runs, <stem>-after.png from above
## when he has got away round the house. Prints how many fighter-frames ended inside a footprint (0 is the pass).

const KParty := preload("res://krator/party/kparty.gd")
const KPartyCombat := preload("res://krator/party/kparty_combat.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")

var scene: Node3D = null
var frame := 0
var phase := 0
var out := ""
var S: KTownSolids = null
var party: Node3D = null
var combat: Node = null
var foe: Node3D = null
var watch: Array = []
var H := {}
var t := 0.0
var into := 0
var gy: Callable


func _initialize() -> void:
	out = OS.get_environment("TOWN_SOLIDS_OUT")
	if out == "":
		out = "user://town_solids"
	scene = (load("res://esper.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _pick_house() -> Dictionary:
	for S_v: Variant in S.solids:
		var h: Dictionary = S_v
		if h.is_empty() or str(h["kind"]) != "house":
			continue
		var pts: PackedVector2Array = h["pts"]
		var e0 := pts[1] - pts[0]
		var e1 := pts[2] - pts[1]
		if e0.length() < 6.0 or e1.length() < 6.0 or e0.length() > 16.0 or e1.length() > 16.0:
			continue
		var c := (pts[0] + pts[2]) * 0.5
		var n := e1.normalized()
		var half := e1.length() * 0.5
		var clear := true
		for k: float in [-1.0, 1.0]:
			for s: float in [3.0, 5.0, 7.0, 9.0, 11.0]:
				for tt: float in [-3.0, 0.0, 3.0]:
					var p := c + n * k * (half + s) + e0.normalized() * tt
					if not S.inside(Vector3(p.x, NAN, p.y), 0.6).is_empty():
						clear = false
		if clear:
			return {"c": c, "n": n, "half": half, "u": e0.normalized()}
	return {}


func _look(eye_off: Vector3) -> void:
	var c: Vector2 = H["c"]
	var at := Vector3(c.x, float(gy.call(c.x, c.y)) + 1.0, c.y)
	scene.set("walk_mode", false)
	scene.call("_look_from", at + eye_off, at)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 8:
		return false
	if phase == 0:
		var town: Object = scene.get("town")
		if town == null:
			print("town_solids_fight_shot: no town")
			quit(1)
			return true
		S = town.call("fight_solids")
		H = _pick_house()
		if H.is_empty():
			print("town_solids_fight_shot: no open house")
			quit(1)
			return true
		gy = Callable(scene, "height_at")
		party = KParty.new()
		party.name = "SolidsParty"
		party.set_meta("stepped_by_host", true)
		party.set("ground_y", gy)
		(scene.get("people_root") as Node).add_child(party)
		var presets: Array = PlayerAvatar.make_recruitable_pc_presets()
		var c: Vector2 = H["c"]
		var n: Vector2 = H["n"]
		var u: Vector2 = H["u"]
		var half: float = H["half"]
		var wall_at := c + n * (half + 1.2)
		for i in 2:
			var p := wall_at + n * 2.0 + u * (1.6 * float(i))
			party.call("add_member", presets[i], Vector3(p.x, float(gy.call(p.x, p.y)), p.y), 0.0)
		combat = KPartyCombat.new()
		combat.name = "SolidsCombat"
		scene.add_child(combat)
		combat.call("setup", party, false)
		combat.call("_muster")
		combat.call("use_solids", S)
		var pre: Dictionary = (presets[2] as Dictionary).duplicate(true)
		pre["id"] = "raider_solids"
		foe = combat.call("add_foe", pre, Vector3(wall_at.x, float(gy.call(wall_at.x, wall_at.y)), wall_at.y), 0.0, 0.6, "solids")
		if foe == null:
			print("town_solids_fight_shot: no foe (no character pieces?)")
			quit(1)
			return true
		var rs := (combat.call("fighter", foe) as Dictionary)["stats"] as KCombatStats
		rs.routed = true
		watch = (party.get("members") as Array) + [foe]
		phase = 1
		return false
	if phase >= 1 and phase < 4:
		var dt := 1.0 / 30.0
		party.call("step", dt, Vector3.ZERO)
		combat.call("step", dt)
		t += dt
		for m_v: Variant in watch:
			var p := (m_v as Node3D).position
			if not S.inside(Vector3(p.x, NAN, p.z)).is_empty():
				into += 1
		var n: Vector2 = H["n"]
		var u: Vector2 = H["u"]
		if phase == 1:
			_look(Vector3(n.x, 0.0, n.y) * 16.0 + Vector3(u.x, 0.0, u.y) * 7.0 + Vector3(0.0, 6.0, 0.0))
			if t > 1.6:
				scene.call("_capture", out + "-flee.png")
				phase = 2
		elif phase == 2:
			if t > 6.0:
				_look(Vector3(n.x, 0.0, n.y) * 4.0 + Vector3(0.0, 30.0, 0.0))
				phase = 3
		elif phase == 3:
			if t > 6.3:
				scene.call("_capture", out + "-after.png")
				var c2: Vector2 = H["c"]
				var fp := foe.position
				print("town_solids_fight_shot: house at (%.1f, %.1f); the raider ran %.1f m to (%.1f, %.1f); fighter-frames inside a footprint: %d" % [
					c2.x, c2.y, fp.distance_to(Vector3(c2.x, fp.y, c2.y)), fp.x, fp.z, into])
				phase = 4
				quit(0 if into == 0 else 1)
				return true
	return false
