extends SceneTree
## What a porter of Skywatch carries on his own is drawn, headless: the good that the sim says he has, by its kilograms, as many full-size units as they
## fill (KratorSimCrowd.loads_from, krator/character/kchar_load.gd). He has it on him as he goes; where he stands he has set it down beside him, on the
## floor and clear of what is there, for the store takes it only when he is done; and it is his, whoever of the pool he is drawn by. Who has none has
## his hands free: they had a hammer in one hand for fifty kilograms of bronze, and a sack for nothing. (What two of them carry is a crate between them.)
##   python tools/harness.py lock --lane auto --stall 60 --desc "Skywatch loads" -- godot --headless --path godot --script res://tests/skywatch_loads_test.gd
## One morning at the town's own pace, from one haul to the next: as each sets off, as he comes to stand, and as he is done; what lies between is stepped over.

const KCharLoad := preload("res://krator/character/kchar_load.gd")
const KCharPack := preload("res://krator/character/kchar_pack.gd")
const DAY := 44.0
const FROM := 7.6                # o'clock
const DT := 1.0 / 30.0           # seconds a frame
static var SEC := KGamePace.game_min(1.0)      # the game's minutes in a second of the world, as the town runs them
const HAULS := 9
const LATE := 2                  # frames that a figure may be behind the sim
const TAKES := 1.5               # seconds after which he has taken a load up,
const SETS := 3.0                # and set it down, having come to stand (he steps to his place first)
const CARRIES := ["walk_carry", "walk_laden", "walk_sack", "walk_armful", "ual_carry", "walk_tumpline", "walk_pack"]      # (and what one stands in who is asked for these)
const PORTER := "Mesa Undercroft Porter"
# metres:
const LOW := 0.45                # how far over the ground he stands on the lowest point of what he has on him is, at the least,
const NEAR := 0.9                # and how far from him its middle is, at the most
const ON_FLOOR := 0.03           # how far from the floor what he has set down stands,
const REACH := 2.2               # how far from him, at the most,
const CLEAR := 0.2               # how far it keeps from the middle of him, at the least,
const MOVES := 0.002             # and how far it goes while he stands there

var fails := 0
var town: Node3D
var sim: Node3D
var crowd: KratorSimCrowd
var cits: Array
var viewer := Vector3.ZERO
var looks := {"on him": 0, "beside him": 0, "with none": 0, "between two": 0}
var goods := {}                  # good -> the most units of it seen on one porter
var wrong := {}                  # what is wrong -> [times, the first of them]
var late := {}                   # citizen -> frames in a row that what is drawn for him is not what he has
var since := {}                  # citizen -> [goes or stands, for how many seconds]
var stood := {}                  # citizen -> where what he has set down stands
var delivered := 0


func ok(what: String, good: bool) -> void:
	if not good:
		fails += 1
	print(("PASS  " if good else "FAIL  ") + what)


func bad(what: String, how: String) -> void:
	if not wrong.has(what):
		wrong[what] = [0, how]
	wrong[what][0] += 1


func none(what: String) -> bool:
	return not wrong.has(what)


func said(what: String) -> String:
	return "" if none(what) else " (%d looks: %s)" % wrong[what]


func _initialize() -> void:
	_run.call_deferred()


## good and kilograms of what somebody has on his own
static func has(c: Dictionary) -> Array:
	var good := str(c.get("porter_cargo_good", ""))
	var kg := float(c.get("porter_cargo_qty", 0.0)) * SkywatchItemCatalog.get_item_unit_kg(good) if good != "" else 0.0
	return [good, kg] if kg > 0.0 and str(c.get("team_role", "")) == "" else ["", 0.0]


# a checkout may be without some of the clothes and props: who wants one goes without it, instead of an error each time (the watchdogs stop a run
# that repeats one)
func _go_without() -> void:
	for body: String in ["mpfb_male", "mpfb_female"]:
		var fig := KCharFigure.new()
		fig.crowd_lite = true
		root.add_child(fig)
		fig.load_body(KratorSimCrowd.CHAR_DIR, body)
		for glb: String in fig._item_by_glb:
			var path := "%s/%s" % [KratorSimCrowd.CHAR_DIR, glb]
			if not FileAccess.file_exists(path):
				KCharFigure._lite_cache[path] = []
		for id: String in fig.props:
			var model := "%s/%s" % [KratorSimCrowd.CHAR_DIR, String(fig.props[id].get("glb", "pieces/props/%s.glb" % id))]
			if not FileAccess.file_exists(model) and not KCharFigure._prop_cache.has(model):
				KCharFigure._prop_cache[model] = Node3D.new()
		fig.free()


func _run() -> void:
	if not KratorSimCrowd.has_character_pieces():
		print("skywatch_loads_test: no character pieces in this checkout, nothing to look at")
		quit(0)
		return
	_go_without()
	town = (load("res://skywatch.tscn") as PackedScene).instantiate()
	root.add_child(town)
	town.set_process(false)
	town.set_physics_process(false)
	await process_frame
	sim = town.get("sim_layer")
	crowd = sim.get("sim_crowd")
	cits = sim.get("citizens")
	crowd.flush_spawns()
	sim.call("jump_to_clock", DAY, FROM)
	await physics_frame
	var followed := {}                   # a haul (who, and since when) -> true
	for haul in HAULS:
		var who := _next(followed)
		if who.is_empty():
			break
		followed["%d %.2f" % [who["idx"], who["travel_start_min"]]] = true
		_with(who, 2.0)
		_skip(float(who["travel_end_min"]) - 3.0 * SEC)
		_with(who, 8.0)
		var good: String = has(who)[0]
		if good == "":
			continue
		_skip(float(who["task_end_min"]) - 2.4 * SEC)
		_with(who, 4.0)
		delivered += int(has(who)[0] != good or bool(who["moving"]))
	var told: Array[String] = []
	for good: String in goods:
		told.append("%s x%d" % [good, goods[good]])
	ok("there were porters to look at: %d looks at one who goes with a load, %d at one who stands by his, %d at one with none; %d hauls done; %s" % [looks["on him"], looks["beside him"],
		looks["with none"], delivered, ", ".join(told)], looks["on him"] > 100 and looks["beside him"] > 100 and looks["with none"] > 100 and goods.size() >= 3 and delivered > 2)
	for what: String in ["who has goods of his own is drawn with them, and nobody else is", "all of what he has goes into what is drawn of it",
			"as he goes he has it on him, and goes as one who carries", "what is on him is off the ground", "where he stands he has set it down, and has his hands free",
			"it stands on the floor", "and beside him", "it stays there while he does", "and stands in no wall, store or other person",
			"nobody's arms are round nothing", "no porter at work has a thing in his hands that he is not carrying", "it is no less than full size"]:
		ok(what + said(what), none(what))
	_shows_all()
	print("skywatch_loads_test: %s" % ("PASS" if fails == 0 else "FAIL %d" % fails))
	quit(1 if fails > 0 else 0)


# the most that any of them would be given of each good there is, whether or not one was seen with it: his arms or the frame on his back have room for it
func _shows_all() -> void:
	var cat: KratorItemCatalog = crowd.loads_from
	var over: Array[String] = []
	var kinds := 0
	for good: String in SkywatchItemCatalog.ITEM_SPECS:
		var each := float(cat.cargo_holds(good)["unit_kg"]) if cat.good_moves(good) == "" else 0.0
		if each <= 0.0:
			continue
		kinds += 1
		var most := 0.0
		for c: Dictionary in cits:
			if str(c["role"]) == PORTER:
				most = maxf(most, float(sim.call("porter_load_units", c, good)) * SkywatchItemCatalog.get_item_unit_kg(good))
		var takes := cat.cargo_bed_kg(good, KCharLoad.BED)
		if KCharLoad._much(good, most, cat):
			var bed := KCharPack.bed(ceili(most / each - 1e-6), cat.cargo_unit_size(good))
			takes = cat.cargo_bed_kg(good, bed["bed"], 1, bed["height"])
		if most <= 0.0 or most > takes + 0.001:
			over.append("%s: %.1f kg, room for %.1f" % [good, most, takes])
	ok("no porter is ever given more of a good than is drawn on him (%d goods)%s" % [kinds, "" if over.is_empty() else ": " + "; ".join(over)], kinds > 20 and over.is_empty())


# the porter who has just set off with something of his own, of a good not seen yet if there is one; the town goes on until there is somebody
func _next(followed: Dictionary) -> Dictionary:
	for minute in 200:
		var best := {}
		for c: Dictionary in cits:
			if str(c["role"]) != PORTER or not bool(c["moving"]) or has(c)[0] == "" or followed.has("%d %.2f" % [c["idx"], c["travel_start_min"]]):
				continue
			if float(c["travel_end_min"]) - float(sim.get("sim_minute")) < 12.0 * SEC:
				continue
			if best.is_empty() or not goods.has(has(c)[0]) and goods.has(has(best)[0]):
				best = c
		if not best.is_empty():
			return best
		_skip(float(sim.get("sim_minute")) + 1.0)
	return {}


# the town's clock on to `minute`, nobody looking
func _skip(minute: float) -> void:
	while minute - float(sim.get("sim_minute")) > 0.0:
		sim.call("step_minutes", clampf(minute - float(sim.get("sim_minute")), 0.02, 1.0))
	late.clear()
	since.clear()
	stood.clear()


# so many seconds near somebody, frame by frame
func _with(who: Dictionary, seconds: float) -> void:
	for f in ceili(seconds / DT):
		viewer = (who["pos"] as Vector3) + Vector3(4.0, 1.6, 4.0)
		var now := float(sim.get("sim_minute")) + float(sim.get("_accum_min"))
		sim.set("_last_sky_abs_min", now)
		sim.call("tick_frame", DT, floorf(now / 1440.0), fposmod(now / 60.0, 24.0), KGamePace.one_x(), viewer, {})
		for e: Dictionary in crowd.npcs:         # (as the tree does at the end of a frame)
			(e["actor"].get_node("TalkHitbox") as Node3D).force_update_transform()
		_look()


func _look() -> void:
	var bound: Dictionary = sim.get("_slot_to_citizen")
	for slot: int in bound:
		var e: Dictionary = crowd.npcs[slot]
		var fig := e.get("fig") as KCharFigure
		var actor := e["actor"] as Node3D
		var c: Dictionary = cits[bound[slot]]
		if fig == null or not actor.visible or bool(c["hidden"]):
			continue
		var who := "%s %s" % [c["role"], c["idx"]]
		var is_porter := str(c["role"]) == PORTER
		var drawn := actor.get_children().filter(func(n: Node) -> bool: return n.has_meta("krator_good") and not n.is_queued_for_deletion())
		var carries := CARRIES.any(func(clip: String) -> bool: return fig._clip in [clip, "stand_" + clip])
		var mine := has(c)
		var goes := bool(c["moving"])
		var was: Array = since.get(c["idx"], [goes, 0.0, ""])
		since[c["idx"]] = [goes, float(was[1]) + DT, mine[0]] if was[0] == goes and was[2] == mine[0] else [goes, 0.0, mine[0]]
		var secs: float = since[c["idx"]][1]
		looks["between two"] += int(str(c.get("team_role", "")) == "lead")
		if carries and drawn.is_empty() and str(c.get("team_role", "")) == "" and is_porter:
			bad("nobody's arms are round nothing", "%s in %s" % [who, fig._clip])
		if is_porter and str(c["act"]) == "WORK" and (fig.held["R"] != null or fig.held["L"] != null):
			bad("no porter at work has a thing in his hands that he is not carrying", "%s has %s and %s, and carries %.0f kg of %s" % [who, fig.held["R"], fig.held["L"], mine[1], mine[0]])
		var right: bool = drawn.is_empty() if mine[0] == "" else drawn.size() == 1 and str(drawn[0].get_meta("krator_good")) == mine[0] \
			and is_equal_approx(float(drawn[0].get_meta("cargo_kg")), mine[1])
		late[c["idx"]] = 0 if right else int(late.get(c["idx"], 0)) + 1
		if late[c["idx"]] > LATE:
			bad("who has goods of his own is drawn with them, and nobody else is", "%s has %.0f kg of %s and is drawn with %s" % [who, mine[1], mine[0], drawn])
		if not right:
			continue
		if mine[0] == "":
			looks["with none"] += int(is_porter)
			continue
		_at(c, e, fig, drawn[0], mine, carries, secs, who)


# one who has a load of his own, and it is drawn: where it is
func _at(c: Dictionary, e: Dictionary, fig: KCharFigure, load: Node3D, mine: Array, carries: bool, secs: float, who: String) -> void:
	var units := int(load.get_meta("cargo_units", 0))
	goods[mine[0]] = maxi(int(goods.get(mine[0], 0)), units)
	var each := float(load.get_meta("cargo_unit_kg", 0.0))
	if float(load.get_meta("cargo_overflow_kg", 0.0)) > 1e-3 or load.has_meta("cargo_error") or units != ceili(mine[1] / maxf(each, 1e-3) - 1e-5):
		bad("all of what he has goes into what is drawn of it", "%s has %.1f kg of %s: %d units of %.1f kg, %.1f kg too much" % [who, mine[1], mine[0], units, each,
			float(load.get_meta("cargo_overflow_kg", 0.0))])
	if not load.global_transform.basis.get_scale().is_equal_approx(Vector3.ONE):
		bad("it is no less than full size", "%s: %s" % [who, load.global_transform.basis.get_scale()])
	var feet := (e["actor"] as Node3D).global_position
	var its := load.global_transform
	var box := AABB()                    # of its units, as they lie in it
	var first := true
	for part: MeshInstance3D in load.find_children("*", "MeshInstance3D", true, false):
		if not part.is_visible_in_tree() or not _of_unit(part, load):
			continue
		var b := its.affine_inverse() * part.global_transform * part.get_aabb()
		box = b if first else box.merge(b)
		first = false
	if first:
		return
	var low := (its * box).position.y - feet.y
	var middle := its * box.get_center() - feet
	var away := Vector2(middle.x, middle.z).length()
	if bool(c["moving"]):
		stood.erase(c["idx"])
		if secs < TAKES:
			return
		looks["on him"] += 1
		if not carries or away > NEAR:
			bad("as he goes he has it on him, and goes as one who carries", "%s goes in %s, his %s %.1f m from him" % [who, fig._clip, mine[0], away])
		if low < LOW:
			bad("what is on him is off the ground", "%s: his %s is %.2f m over it" % [who, mine[0], low])
		return
	if secs < SETS or e.has("turn"):
		return
	looks["beside him"] += 1
	if carries:
		bad("where he stands he has set it down, and has his hands free", "%s, %s at %s in %s, his %s %.2f m over the ground" % [who, c["act"], c["place_id"], fig._clip, mine[0], low])
		return
	var space := crowd.get_world_3d().direct_space_state
	var ray := PhysicsRayQueryParameters3D.create(load.global_position + Vector3(0.0, 0.4, 0.0), load.global_position - Vector3(0.0, 1.5, 0.0))
	ray.exclude = crowd._talk_hitbox_rids
	var floor := space.intersect_ray(ray)
	var over := (its * box).position.y - (floor["position"] as Vector3).y if not floor.is_empty() else low
	if absf(over) > ON_FLOOR + 0.03:             # (on the shelf of the frame that he has it in)
		bad("it stands on the floor", "%s: his %s is %.2f m over it, at %s" % [who, mine[0], over, c["place_id"]])
	var him := its.affine_inverse() * feet - box.get_center()
	var edge := Vector2(maxf(0.0, absf(him.x) - box.size.x * 0.5), maxf(0.0, absf(him.z) - box.size.z * 0.5)).length()
	if away > REACH or edge < CLEAR:
		bad("and beside him", "%s: the middle of his %s is %.2f m from him, its side %.2f, at %s" % [who, mine[0], away, edge, c["place_id"]])
	if stood.has(c["idx"]) and (stood[c["idx"]] as Vector3).distance_to(load.global_position) > MOVES:
		bad("it stays there while he does", "%s: his %s goes %.3f m in a frame" % [who, mine[0], (stood[c["idx"]] as Vector3).distance_to(load.global_position)])
	var just_now := not stood.has(c["idx"])
	stood[c["idx"]] = load.global_position
	var shape := BoxShape3D.new()
	shape.size = (box.size - Vector3(0.1, 0.16, 0.1)).max(Vector3(0.05, 0.05, 0.05))
	var ask := PhysicsShapeQueryParameters3D.new()
	ask.shape = shape
	ask.transform = its * Transform3D(Basis.IDENTITY, box.get_center() + Vector3(0.0, 0.06, 0.0))
	ask.collide_with_areas = true
	for hit: Dictionary in space.intersect_shape(ask, 8):
		var what := hit["collider"] as Node3D
		if what == null or what is Area3D and what.name != "StoragePickArea":
			continue
		if what.has_meta("krator_talk_npc") and (not just_now or not (what.get_parent() as Node3D).visible or _walks(what.get_parent())):
			continue                     # (who comes by later, comes by)
		bad("and stands in no wall, store or other person", "%s at %s: his %s is in %s" % [who, c["place_id"], mine[0], what.get_path()])
		break


func _walks(actor: Node) -> bool:
	return crowd.npcs.any(func(e: Dictionary) -> bool: return e["actor"] == actor and bool(e.get("moving", false)))


# whether a part is one of the goods, not of what he has them in
static func _of_unit(part: Node, load: Node3D) -> bool:
	while part.get_parent() != load:
		part = part.get_parent()
	return part.name.begins_with("Unit_")
