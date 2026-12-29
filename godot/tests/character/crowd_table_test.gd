extends SceneTree
## Every activity of data/characters/activities.json, given to a crowd person who stands at a stop with nothing there to sit at or work at
## (krator/sim_crowd.gd), headless:
##   <godot> --headless --path godot --script res://tests/character/crowd_table_test.gd
## They play one of the clips the table lists for it, hold its props, and sit on no chair that is not there. The first part asks the crowd
## and needs only the tracked tables. The second has a man and a woman walk from stop to stop, and looks at what they play and hold; it is
## skipped in a checkout with no character pieces. The table's overrides, and people a sim drives: tests/character/crowd_activity_test.gd.

const Crowd := preload("res://krator/sim_crowd.gd")
const DIR := "res://data/characters/"
## activities with nothing to do for one who stands on open ground (a walk, an oar, a mount, a milking stool, a palm): these people stand
## as the idle do. The list may only shrink
const STANDS := [
	"MOVE", "WALK", "TRAVEL", "KORA", "DEPART", "FLEE", "HAUL", "DELIVER", "FETCH_WATER", "TURN_WHEEL", "PATROL", "SCOUT", "EXPLORE", "ESCORT",
	"FOLLOW", "DRIVE", "DRIVE_BACK", "HERD", "DISEMBARK", "ROW", "MILK", "RIDE_CAMEL", "LEAD_CAMEL", "CARRY_BASKET", "SPIN_WOOL", "BURN_GOURD",
	"CARRY_TUMPLINE", "LEAD_LLAMA", "BANQUET_RECLINE", "HARVEST_DATES", "KORA_WHEEL", "CARRY", "PORTER", "CARRY_BODY", "PROCESS", "RAID_DRIVE",
	"CHASE_RAID", "TRAM_ORE",
]
const WHO := {"people": "northern_pass_caravaneers", "tier": "cempu_yak_teamster"}
const HIGH := [0.32, 0.75]                  # of the hips' height standing: so high they are on a chair, whatever its height; on the ground, under it

var fails := 0
var passes := 0
var acts := {}
var chairs := {}                            # the clips that clips.json keyed on a chair, a stool or a bench


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail.left(600) + ")") if detail != "" else "")


func _initialize() -> void:
	acts = JSON.parse_string(FileAccess.get_file_as_string(DIR + "activities.json"))["activities"]
	for c: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(DIR + "clips.json"))["clips"]:
		if (c.get("scene", []) as Array).any(func(s: Dictionary) -> bool: return s["at"][1] >= 0.0 and absf(s["at"][2]) < 0.3):
			chairs[c["key"]] = true
	Crowd._ensure_peoples()
	_asked()
	if FileAccess.file_exists(DIR + "pieces/mpfb_male/anims.glb") and FileAccess.file_exists(DIR + "pieces/mpfb_female/anims.glb"):
		await _walked()
	else:
		print("SKIP  no character pieces: the figures' clips and props are not looked at")
	print("crowd_table_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


## what the table says of an activity for these people: the nearest that lists clips, and the nearest that names props
func _said(act: String) -> Dictionary:
	var e: Dictionary = acts[act]
	while e.has("alias"):
		e = acts[e["alias"]]
	var out := {"clips": e["clips"], "prop": e.get("prop")}
	for by: Array in [["by_people", WHO["people"]], ["by_role", WHO["tier"]]]:
		var o: Variant = (e.get(by[0], {}) as Dictionary).get(by[1])
		if o is String:
			out["clips"] = [o]
		elif o is Dictionary:
			out.merge(o, true)
	return out


## whether that is one of its clips, or one of them done on the ground, that a chair's clip has there
func _its(clip: String, said: Dictionary) -> bool:
	return (said["clips"] as Array).has(clip) or (clip.begins_with("sit_floor") and (said["clips"] as Array).any(func(c: String) -> bool: return chairs.has(c) or c == "dozing"))


func _asked() -> void:
	print("--- the crowd is asked")
	var crowd: Node3D = Crowd.new()
	var other := {}
	var sat := {}
	for act: String in acts:
		for s in 24:
			var e := {"seed": 100 + s * 37, "people": WHO["people"], "tier": WHO["tier"], "body": "mpfb_male", "role_act": "idle", "fig": null}
			var clip: String = crowd.call("_pick_idle_clip", e, Crowd._wp(Vector3.ZERO, 5.0, act))
			if not _its(clip, _said(act)):
				other[act] = clip
			if chairs.has(clip):
				sat[act] = clip
	crowd.free()
	var short := other.keys().filter(func(a: String) -> bool: return not STANDS.has(a))
	ok("a person with one of the table's %d activities is given one of its clips" % acts.size(), short.is_empty(), "%d are not: %s" % [short.size(), str(short)])
	ok("and those with nothing to do there are no more than they were", STANDS.all(func(a: String) -> bool: return other.has(a)), str(STANDS.filter(func(a: String) -> bool: return not other.has(a))))
	ok("nobody is given a chair's clip with no chair there", sat.is_empty(), str(sat))


func _walked() -> void:
	print("--- a man and a woman walk from one to the next")
	var stops := []
	for act: String in acts:
		stops.append(Crowd._wp(Vector3(0.0, 0.0, stops.size() * 0.5), 1.0, act))          # (a second: who arrives takes his last step first)
	var crowd: Node3D = Crowd.new()
	var specs: Array[Dictionary] = []
	for b: String in ["mpfb_male", "mpfb_female"]:
		specs.append({"id": b, "people": WHO["people"], "tier": WHO["tier"], "body": b, "seed": 100 + 37 * specs.size(), "exact_start": true, "schedule_kind": "town",
			"walk_speed": 1.4, "schedules": {"day": stops, "night": stops}})
	crowd.set("spawn_specs", specs)
	root.add_child(crowd)
	crowd.call("flush_spawns")
	await process_frame
	var keys := acts.keys()
	var other := {}
	var bare := {}
	var sat := {}
	var held := 0
	var seen := {}
	var up := []                              # how high each one's hips are, standing
	for e: Dictionary in crowd.get("npcs"):
		up.append(_hips(e["fig"], "idle"))
	for k in 40 * stops.size():
		crowd.call("step_crowd", 0.05, 12.0, 1.0, Vector3(0.0, 1.6, 4.0))
		for i in 2:
			var e: Dictionary = crowd.get("npcs")[i]
			var at: int = int(e["wp_idx"])
			if bool(e["moving"]) or seen.has([i, at]) or String(e["playing_clip"]) != String(e["idle_clip"]):
				continue
			seen[[i, at]] = true
			var fig: Node3D = e["fig"]
			var said := _said(keys[at])
			var clip := String(fig.get("_clip"))
			if not _its(clip, said) and not STANDS.has(keys[at]):
				other[keys[at]] = clip
			if said["prop"] is Dictionary:
				for side: String in ["R", "L"]:
					var id: Variant = (said["prop"] as Dictionary).get(side)
					if id != null and FileAccess.file_exists(DIR + "pieces/props/%s.glb" % id):
						held += 1
						if (fig.get("held") as Dictionary).get(side) != id:
							bare[keys[at]] = id
			var hips: float = _hips(fig, clip) / float(up[i])
			if chairs.has(clip) or (clip.begins_with("sit") and hips > HIGH[0] and hips < HIGH[1]):
				sat[keys[at]] = "%s, the hips at %.2f of their height standing" % [clip, hips]
		if seen.size() == 2 * stops.size():
			break
	ok("both have been to every stop", seen.size() == 2 * stops.size(), "%d of %d" % [seen.size(), 2 * stops.size()])
	ok("the figures play one of their activity's clips", other.is_empty(), "%d do not: %s" % [other.size(), str(other)])
	ok("and hold its props, where they are in the checkout (%d looked at)" % held, held > 40 and bare.is_empty(), "%d do not: %s" % [bare.size(), str(bare)])
	ok("nobody sits at a chair's height over bare ground", sat.is_empty(), str(sat))
	crowd.free()


## how high a clip has a figure's hips, metres, at its middle
func _hips(fig: Node3D, clip: String) -> float:
	var lib: Animation = (fig.get("player") as AnimationPlayer).get_animation(clip)
	var t := lib.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	return lib.position_track_interpolate(t, lib.length * 0.5).y if t >= 0 else NAN
