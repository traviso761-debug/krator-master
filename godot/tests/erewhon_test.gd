extends SceneTree
## R1 Exit Gate Test: Erehwon + Parameterized Lake Towns + Gallery Registration.
##   & godot_console --headless --path godot --script res://tests/erewhon_test.gd

const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const APART := 0.7            # metres from one spot to the next, at the least
const ON_ONE_SPOT := 0.6      # two people nearer than this stand on one spot (the town audit's C11)

const REQUIRED_FILES := [
	"res://data/erewhon/ground.json",
	"res://data/erewhon/near.bin",
	"res://data/erewhon/mid.bin",
	"res://data/erewhon/erewhon-laid.json",
	"res://data/erewhon/kits/xanadu.glb",
	"res://data/erewhon/kits/xanadu-citadel.glb",
	"res://data/xanadu-lake-shore/meta.json",
	"res://data/xanadu-lake-shore/height.f32",
	"res://data/xanadu-lake/towns.json",
	"res://erewhon.tscn",
	"res://xanadu_lake_town.tscn",
]

var fails := 0
var passes := 0
var phase := 0
var frame := 0
var er_scene: Node3D = null
var lt_scene: Node3D = null
var _walk_targets: Array = []
var _walk_idx := 0
var _walk_ticks := 0
var _walk_grounded := 0


## er_works' trees and reeds, told where they stand and not drawn (a MultiMesh gives no transforms back in a headless run)
class Trees extends "res://erewhon/er_works.gd":
	var at := PackedVector2Array()

	func _emit_tree_mm(_to: Node3D, _name: String, xfs: Array, _cypress: bool) -> void:
		for xf: Transform3D in xfs:
			at.append(Vector2(xf.origin.x, xf.origin.z))

	func _emit_reeds_mm(_to: Node3D, xfs: Array) -> void:
		_emit_tree_mm(null, "", xfs, false)


func ok(label: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", label, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", label, ("  (" + detail + ")") if detail != "" else "")


func _count_class(n: Node, cls_name: String) -> int:
	return n.find_children("*", cls_name, true, false).size()


func _count_trimesh(n: Node) -> int:
	var c := 0
	for ch in n.find_children("*", "CollisionShape3D", true, false):
		if (ch as CollisionShape3D).shape is ConcavePolygonShape3D:
			c += 1
	return c


func _is_untextured_opaque(m: Material) -> bool:
	if not (m is StandardMaterial3D):
		return false
	var sm := m as StandardMaterial3D
	if sm.albedo_texture != null:
		return false
	if sm.emission_enabled or sm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
		return false
	return true


func _count_untextured_arch_meshes(n: Node) -> int:
	if n == null:
		return 0
	var bad := 0
	for ch in n.find_children("*", "MeshInstance3D", true, false):
		var mi := ch as MeshInstance3D
		if mi.mesh == null:
			continue
		if mi.material_override != null:
			if _is_untextured_opaque(mi.material_override):
				bad += 1
		else:
			for si in range(mi.mesh.get_surface_count()):
				var ms: Material = mi.mesh.surface_get_material(si)
				if _is_untextured_opaque(ms):
					bad += 1
	return bad


func _initialize() -> void:
	var missing: Array = []
	for f: String in REQUIRED_FILES:
		if not FileAccess.file_exists(f):
			missing.append(f)
	ok("R1 required files present", missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	er_scene = (load("res://erewhon.tscn") as PackedScene).instantiate() as Node3D
	er_scene.set("enable_crowd", false)   # headless checks focus on ground/kits/interiors/sim logic; GPU visual renders test full rigged crowd
	root.add_child(er_scene)


func _physics_process(_dt: float) -> bool:
	frame += 1
	if phase == 0 and frame == 4:
		_check_erewhon_ground()
		_check_erewhon_town_and_interiors()
		_check_erewhon_seats()
		_check_erewhon_spots()
		_check_erewhon_on_foot()
		_check_erewhon_sim()
		phase = 1
		_walk_targets = [
			Vector2(0.0, -48.0),
			Vector2(0.0, 45.0),
			Vector2(-14.0, 310.0),
			Vector2(32.0, -612.0),
		]
		_walk_idx = 0
		_walk_ticks = 0
		_walk_grounded = 0
		_teleport_walker(_walk_targets[0])
	elif phase == 1:
		var wk: CharacterBody3D = er_scene.get("walker")
		if wk != null:
			if wk.is_on_floor():
				_walk_grounded += 1
		_walk_ticks += 1
		if _walk_ticks >= 32:
			ok("Walker grounded at checkpoint %d (%s)" % [_walk_idx, str(_walk_targets[_walk_idx])], _walk_grounded >= 2, "grounded=%d/32 y=%.2f" % [_walk_grounded, wk.global_position.y if wk != null else 0.0])
			_walk_idx += 1
			_walk_ticks = 0
			_walk_grounded = 0
			if _walk_idx < _walk_targets.size():
				_teleport_walker(_walk_targets[_walk_idx])
			else:
				phase = 2
				root.remove_child(er_scene)
				er_scene.free()
				er_scene = null
				lt_scene = (load("res://xanadu_lake_town.tscn") as PackedScene).instantiate() as Node3D
				lt_scene.set("enable_crowd", false)
				root.add_child(lt_scene)
	elif phase == 2:
		_check_lake_towns()
		_check_gallery()
		print("\n=== R1 EXIT GATE SUMMARY: %d passed, %d failed ===" % [passes, fails])
		quit(0 if fails == 0 else 1)
		return true
	return false


func _teleport_walker(pt: Vector2) -> void:
	er_scene.set("walk_mode", true)
	er_scene.call("_place_walker", pt.x, pt.y)


func _check_erewhon_ground() -> void:
	var m: Dictionary = er_scene.get("metrics")
	var g: RefCounted = er_scene.get("ground")
	var gm: Dictionary = g.get("meta")
	var px: Vector2 = g.get("site_px")
	ok("Erehwon ground loaded (%d ms)" % int(m.get("ground_ms", -1)), bool(m.get("ground_loaded", false)))
	ok("Erehwon reconciled pin (841.0, 1507.9)", px.distance_to(Vector2(841.0, 1507.9)) < 0.05, str(px))
	var h_quay := float(g.height_at(0.0, -82.0))
	var h_cit := float(g.height_at(0.0, 350.0))
	var h_isl := float(g.height_at(-20.0, -613.0))
	var h_chan := float(g.height_at(-20.0, -350.0))
	ok("Erehwon bathymetry & terraces (quay=%.1f, cit=%.1f, isl=%.1f, chan=%.1f)" % [h_quay, h_cit, h_isl, h_chan],
		h_quay > -519.0 and h_cit > -485.0 and h_isl > -515.0 and h_chan < -523.0)
	var bad := 0
	for zi in range(-24, 25, 2):
		for xi in range(-24, 25, 2):
			var h := float(g.height_at(float(xi) * 250.0, float(zi) * 250.0))
			if is_nan(h) or h < -2400.0 or h > 7000.0:
				bad += 1
	ok("Erehwon zero NaN/wild terrain samples", bad == 0, "bad=%d" % bad)
	# the open-sided lots (erewhon.gd OPEN_LOT_KEYS: the teahouses) stand on level pads: no ground over the seat anywhere
	# in their footprint (the uphill half of a pavilion buried under the street before, 2026-12-17)
	var town: RefCounted = er_scene.get("town")
	var open_keys: Array = (er_scene.get_script() as Script).get_script_constant_map().get("OPEN_LOT_KEYS", [])
	var pads := 0
	var over := 0
	var worst := 0.0
	for L_v: Variant in (town.call("_plan_lots") as Array):
		var L: Dictionary = L_v
		if not str(L.get("key", "")) in open_keys:
			continue
		pads += 1
		var c := cos(float(L["ry"]))
		var sn := sin(float(L["ry"]))
		for vi in range(-4, 5):
			for ui in range(-4, 5):
				var u := float(ui) / 8.0 * float(L["w"])
				var v := float(vi) / 8.0 * float(L["d"])
				var h := float(g.height_at(float(L["x"]) + u * c + v * sn, float(L["z"]) - u * sn + v * c)) - float(L["y"])
				worst = maxf(worst, h)
				if h > 0.1:
					over += 1
	ok("Erehwon open lots on level ground (no ground over the seat in their footprint)", pads >= 4 and over == 0,
		"lots=%d over=%d worst=%.2f m pad_nodes=%d" % [pads, over, worst, int((g.get("stats") as Dictionary).get("pad_nodes", 0))])
	var lake: Dictionary = gm.get("lake", {})
	ok("Lake Erehwon at -520.0 m", absf(float(lake.get("level_m", 0.0)) + 520.0) < 0.1)


func _check_erewhon_town_and_interiors() -> void:
	var m: Dictionary = er_scene.get("metrics")
	var st: Dictionary = er_scene.get("stats")
	var it: RefCounted = er_scene.get("interiors")
	var ist: Dictionary = it.get("stats") if it != null else {}
	var wr: Node = er_scene.get("works_root")
	var tr: Node = er_scene.get("town_root")
	ok("Erehwon town built headless (%d ms)" % int(m.get("town_ms", -1)), bool(m.get("town_loaded", false)))
	ok("All laid Erehwon lots from Xanadu kits, zero massing boxes",
		int(st.get("kit_lots", 0)) >= 140 and int(st.get("massing_lots", 1)) == 0,
		"kit=%d massing=%d" % [int(st.get("kit_lots", 0)), int(st.get("massing_lots", 0))])
	ok("Zero English Label3D in Erehwon scene", _count_class(er_scene, "Label3D") == 0)
	var trim := _count_trimesh(er_scene)
	ok("Zero ConcavePolygonShape3D (trimesh) colliders in Erehwon", trim == 0, "trimesh=%d" % trim)
	ok("Erehwon interiors populated with BoxShape3D colliders",
		int(ist.get("halls", 0)) >= 4 and int(ist.get("pieces", 0)) >= 14 and int(ist.get("box_colliders", 0)) >= 30 and int(ist.get("trimesh_colliders", 1)) == 0,
		"halls=%d pieces=%d boxes=%d" % [int(ist.get("halls", 0)), int(ist.get("pieces", 0)), int(ist.get("box_colliders", 0))])
	ok("Erehwon hero props & flora built", int(st.get("works_hero_props", 0)) >= 5 and int(st.get("works_trees", 0)) >= 50,
		"props=%d trees=%d" % [int(st.get("works_hero_props", 0)), int(st.get("works_trees", 0))])
	if wr != null and tr != null:
		var er_interiors: Node = tr.find_child("Interiors", true, false)
		ok("Interiors and Works nodes attached cleanly", er_interiors != null and wr.find_child("HeroPropColliders", true, false) != null)
		var er_untex := _count_untextured_arch_meshes(er_interiors)
		ok("Zero untextured StandardMaterial3D meshes in Erehwon Interiors", er_untex == 0, "untextured=%d" % er_untex)
	# the Xanadu furnishing pass (XaFurnish): kit buildings' ground floors, hall programs, street furniture
	ok("Xanadu furnishing: rooms furnished from the subset pack, no piece missing",
		int(ist.get("furnished_rooms", 0)) >= 100 and int(ist.get("furniture", 0)) >= 700 and (ist.get("furnish_missing", ["?"]) as Array).is_empty()
			and str(ist.get("furnish_pack", "")).ends_with("xanadu/props"),
		"rooms=%d pieces=%d dropped=%d missing=%s pack=%s" % [int(ist.get("furnished_rooms", 0)), int(ist.get("furniture", 0)),
			int(ist.get("furniture_dropped", 0)), str(ist.get("furnish_missing", [])), str(ist.get("furnish_pack", ""))])
	ok("Xanadu street furniture on the square, the halt and the shrines", int(ist.get("street_props", 0)) >= 14,
		"placed=%d skipped=%d" % [int(ist.get("street_props", 0)), int(ist.get("street_skipped", 0))])
	var bed_pts: Array = []
	for r_v: Variant in (ist.get("records", []) as Array):
		if str((r_v as Dictionary).get("use", "")) == "bed":
			bed_pts.append(Vector2(float(r_v["x"]), float(r_v["z"])))
	var sim: Node = er_scene.get("sim")
	var off_bed := 0
	var on_bed := 0
	if sim != null:
		var places: Dictionary = sim.get("places")
		for pid: String in places.keys():
			var p: Dictionary = places[pid]
			if not p.has("lot"):
				continue
			for b_v: Variant in (p.get("beds", []) as Array):
				var b: Vector2 = b_v
				var near := false
				for q_v: Variant in bed_pts:
					if b.distance_to(q_v) < 0.6:
						near = true
						break
				if near:
					on_bed += 1
				elif not XaFurnish.ROOMS.has(str(p.get("key", ""))):
					pass   # a lot the pass does not furnish keeps the sim's grid
				elif (XaFurnish.plan_lot(p["lot"])["beds"] as Array).is_empty():
					pass   # nor does one it furnishes with no bed (a workplace: the smithy, the teahouse, the baths)
				else:
					off_bed += 1
	ok("Sim beds in furnished houses lie on drawn beds", on_bed >= 300 and off_bed == 0, "on=%d off=%d" % [on_bed, off_bed])


## the open-air pieces set down right: the quays and washing stairs by the lake as their kit drew them for it, the garden and the parterre level
## and out of the road
func _check_erewhon_seats() -> void:
	var town: RefCounted = er_scene.get("town")
	var g: RefCounted = er_scene.get("ground")
	var floors: Dictionary = (town.get_script() as Script).get_script_constant_map()["FLOORS"].duplicate()
	floors["xa_quay"] = [[-12.0, -3.5, 12.0, 3.5, 1.15, 1.15]]
	floors["xa_ghat"] = [[-9.4, -8.0, 9.4, -2.0, 0.03, 0.03], [-9.4, -2.0, 9.4, 8.0, -0.22, -2.64]]
	var LAKE := -520.0
	var afloat: Array = []      # the small quays whose boats hang over the lake or lie under it: how high the bottom of their hulls is, and the top
	var stairs: Array = []      # the washing stairs that do not run down into the lake, or whose landing is not at the shore
	var buried: Array = []      # ground over a floor
	var in_road: Array = []
	var n := 0
	for L: Dictionary in town.call("_plan_lots"):
		var key := str(L["key"])
		if not key in ["xa_quay", "xa_ghat", "xa_harbour_quay", "xa_garden", "xa_parterre"]:
			continue
		n += 1
		var at := Transform3D(Basis(Vector3.UP, float(L["ry"])), Vector3(float(L["x"]), float(L["y"]), float(L["z"])))
		if key == "xa_quay" and (at.origin.y - 0.35 > LAKE - 0.1 or at.origin.y + 0.46 < LAKE + 0.1):
			afloat.append([L["id"], snappedf(at.origin.y - 0.35 - LAKE, 0.01), snappedf(at.origin.y + 0.46 - LAKE, 0.01)])
		if key == "xa_ghat":
			var low := at * Vector3(0.0, -2.75, 8.0)
			var back := at * Vector3(0.0, -0.28, -9.0)      # (a step under its landing)
			if low.y > LAKE or float(g.height_at(low.x, low.z)) > LAKE or absf(float(g.height_at(back.x, back.z)) - back.y) > 0.3 or absf(at.origin.y - LAKE - 1.2) > 0.1:
				stairs.append([L["id"], "foot %.2f over the lake, its bed %.2f, the shore %.2f over the landing" % [low.y - LAKE,
					float(g.height_at(low.x, low.z)) - LAKE, float(g.height_at(back.x, back.z)) - back.y]])
		var worst := 0.0
		for f: Array in floors.get(key, []):
			for j in 13:
				for i in 13:
					var p := at * Vector3(lerpf(f[0], f[2], i / 12.0), lerpf(f[4], f[5], j / 12.0), lerpf(f[1], f[3], j / 12.0))
					if key == "xa_harbour_quay" or (key == "xa_garden" and f[5] < f[4]):      # its yard is the shore's own; the steps run out into the ground
						continue
					worst = maxf(worst, float(g.height_at(p.x, p.z)) - p.y)
					for w: Dictionary in (town.get("laid") as Dictionary)["ways"]:
						for k in range(1, (w["pts"] as Array).size()):
							var a := Vector2(w["pts"][k - 1][0], w["pts"][k - 1][1])
							var b := Vector2(w["pts"][k][0], w["pts"][k][1])
							var q := Vector2(p.x, p.z)
							if q.distance_to(Geometry2D.get_closest_point_to_segment(q, a, b)) < float(w["w"]) * 0.5 and not in_road.has(L["id"]):
								in_road.append(L["id"])
		if worst > 0.08:
			buried.append([L["id"], key, snappedf(worst, 0.01)])
	ok("Erehwon's moored boats float", afloat.is_empty() and n == 8, str(afloat))
	ok("Erehwon's washing stairs run from the shore down into the lake", stairs.is_empty(), str(stairs))
	ok("Erehwon's landings, quays, garden and parterre stand clear of the ground", buried.is_empty(), str(buried))
	ok("Erehwon's open-air pieces stand clear of the roads", in_road.is_empty(), str(in_road))
	# on what is drawn: a lamp's post up to its lantern, and nothing across the garden's gates
	var post := _drawn_between("xanadu:xa_harbour_quay#0", Vector3(8.0, 3.0, -4.4), Vector3(9.0, 3.0, -4.4)) and _drawn_between("xanadu:xa_harbour_quay#0", Vector3(-9.0, 3.0, -4.4), Vector3(-8.0, 3.0, -4.4))
	ok("Erehwon's quay lamps have a post up to the lantern", post)
	var shut: Array = [-6.0, 0.0, 6.0].filter(func(u: float) -> bool: return _drawn_between("xanadu:xa_garden#0", Vector3(u, 0.8, 17.0), Vector3(u, 0.8, 13.0)))
	ok("Erehwon's garden gates are open, its wall between them stands", shut.is_empty() and _drawn_between("xanadu:xa_garden#0", Vector3(3.0, 0.8, 17.0), Vector3(3.0, 0.8, 13.0))
		and _drawn_between("xanadu:xa_garden#0", Vector3(12.0, 0.8, 17.0), Vector3(12.0, 0.8, 13.0)), "shut at u %s" % str(shut))


func _drawn_between(proto: String, a: Vector3, b: Vector3) -> bool:
	for s: Dictionary in ((er_scene.get("town").get("city").get("protos") as Dictionary)[proto] as Dictionary)["surfaces"]:
		var V: PackedVector3Array = s["arrays"][Mesh.ARRAY_VERTEX]
		var I: Variant = s["arrays"][Mesh.ARRAY_INDEX]
		for k in range(0, (I as PackedInt32Array).size() if I != null else V.size(), 3):
			var t: Array = [k, k + 1, k + 2].map(func(i: int) -> Vector3: return V[I[i]] if I != null else V[i])
			if Geometry3D.segment_intersects_triangle(a, b, t[0], t[1], t[2]) != null:
				return true
	return false


## where the town's people stand in the open: a spot for each who works at a place, and every spot dry, on the floor that is drawn there, clear of
## whatever is solid and of the trees, and apart from all the others
func _check_erewhon_spots() -> void:
	var sim: Node = er_scene.get("sim")
	var town: RefCounted = er_scene.get("town")
	var g: RefCounted = er_scene.get("ground")
	var space := er_scene.get_world_3d().direct_space_state
	var trees := Trees.new()
	trees.call("_build_flora", town, g, null)
	var one := PhysicsShapeQueryParameters3D.new()      # somebody who stands there, from the shins up
	one.shape = CapsuleShape3D.new()
	one.shape.radius = 0.3
	one.shape.height = 1.45
	one.exclude = [(er_scene.get("walker") as CharacterBody3D).get_rid()]
	var at_work := {}
	for c: Dictionary in sim.get("citizens"):
		at_work[c["work"]] = int(at_work.get(c["work"], 0)) + 1
	var few: Array = []
	var wet: Array = []
	var off: Array = []
	var hit: Array = []
	var near: Array = []
	var all: Array = []
	for p: Dictionary in (sim.get("places") as Dictionary).values():
		if not bool(p["outdoor"]):
			continue
		if int(p.get("work_spots", (p["spots"] as Array).size())) < int(at_work.get(p["id"], 0)):
			few.append([p["id"], at_work[p["id"]]])
		for q: Vector2 in p["spots"]:
			var y := _floor(q)
			var under := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(q.x, y + 1.0, q.y), Vector3(q.x, y - 1.0, q.y), 0xFFFFFFFF, one.exclude))
			one.transform.origin = Vector3(q.x, y + 0.3 + 0.725, q.y)
			var by := space.intersect_shape(one, 1)
			if y < -519.99:
				wet.append([p["id"], q])
			if under.is_empty() or absf(float(under["position"].y) - y) > 0.2:      # (a street is drawn up to 0.18 m over the ground that is solid)
				off.append([p["id"], q, snappedf(y - float(under.get("position", Vector3.INF).y), 0.01)])
			if not by.is_empty() or Array(trees.at).any(func(t: Vector2) -> bool: return t.distance_to(q) < 1.0):
				hit.append([p["id"], q, by[0]["collider"].name if not by.is_empty() else "a tree"])
			if all.any(func(o: Vector2) -> bool: return o.distance_to(q) < APART):
				near.append([p["id"], q])
			all.append(q)
	ok("Erehwon has a spot in the open for each who works there", few.is_empty(), str(few))
	ok("Erehwon's spots are dry (%d of them)" % all.size(), wet.is_empty(), _some(wet))
	ok("and on the floor that is there", off.is_empty(), _some(off))
	ok("and clear of all that is solid, and of the trees (%d)" % trees.at.size(), hit.is_empty() and trees.at.size() > 100, _some(hit))
	ok("and each %.1f m or more from the next" % APART, near.is_empty(), _some(near))


## the player walks to where people work in the open: onto the quays, down the washing stairs, in between the fish racks. From one side or
## another of the piece, straight there
func _check_erewhon_on_foot() -> void:
	var sim: Node = er_scene.get("sim")
	var wk: CharacterBody3D = er_scene.get("walker")
	var tried := 0
	var lost: Array = []
	for p: Dictionary in (sim.get("places") as Dictionary).values():
		if not bool(p["outdoor"]) or not p.has("lot"):
			continue
		var L: Dictionary = p["lot"]
		var mid := Vector2(float(L["x"]), float(L["z"]))
		var out := Vector2(float(L["w"]), float(L["d"])) * 0.5 + Vector2(2.0, 2.0)
		for k in int(p.get("work_spots", 1)):
			var to: Vector2 = p["spots"][k]
			var there := false
			var end := Vector3.ZERO
			var from: Array = []       # behind the piece and before it, straight and slantwise, and at its ends
			for u: float in [0.0, -4.0, 4.0, -8.0, 8.0]:
				from.append_array([Vector2(u, -out.y), Vector2(u, out.y)])
			for u: float in [-out.x, out.x]:
				from.append(Vector2(u, (to - mid).rotated(float(L["ry"])).y))
			for q: Vector2 in from:
				var at := mid + q.rotated(-float(L["ry"]))
				wk.global_position = Vector3(at.x, _floor(at) + 0.1, at.y)
				wk.velocity = Vector3.ZERO
				for tick in 60 + int(at.distance_to(to) * 12.0):
					var way := (to - Vector2(wk.global_position.x, wk.global_position.z))
					if way.length() < 0.15:
						break
					way = way.normalized() * 6.0
					var on := Vector3(way.x, 0.0, way.y) / 60.0      # (up a low step as the player goes up one: esper.gd _physics_process)
					var by := wk.move_and_collide(on, true) if wk.is_on_floor() else null
					if by != null and by.get_normal().y < 0.58 and not wk.test_move(wk.global_transform.translated(Vector3(0.0, 0.65, 0.0)), on):
						wk.global_position.y += 0.42
					wk.velocity = Vector3(way.x, -0.5 if wk.is_on_floor() else wk.velocity.y - 20.0 / 60.0, way.y)
					wk.move_and_slide()
				end = wk.global_position
				there = Vector2(end.x, end.z).distance_to(to) < 0.2 and absf(end.y - _floor(to)) < 0.25
				if there:
					break
			tried += 1
			if not there:
				lost.append([p["id"], k, to, end])
	ok("Erehwon's player gets on foot to where people work in the open (%d spots)" % tried, lost.is_empty() and tried > 0, _some(lost))


## where one stands in Erewhon: on what is drawn there (krator/sim/town/ktown_footing.gd)
func _floor(at: Vector2) -> float:
	return (er_scene.get("sim") as Node).get("footing").call("floor_at", at)


func _some(them: Array) -> String:
	return "%d: %s" % [them.size(), str(them.slice(0, 5))] if not them.is_empty() else ""


## a day of the town's people, looked at every ten minutes: nobody who stands in the open is on somebody else's spot, and by day there are
## people about out of doors. (Who wants company goes to the nearest place that has room for it, not the whole town to the square:
## er_sim_layer.gd _nearest_social)
func _check_erewhon_day(sim: Node) -> void:
	var on := {}                      # place id -> how often somebody stood on another there
	var most := 0
	var about := {}                   # hour -> how many stand in the open
	var company := {}                 # ... for company
	var square := {}                  # ... and on the square
	for m in range(10, 1441, 10):
		sim.call("step_minutes", 10.0)
		var them := []
		var cells := {}
		for c: Dictionary in sim.get("citizens"):
			var at: Dictionary = sim.call("citizen_pos", c)
			if bool(at["outdoor"]) and not bool(at["moving"]):
				(cells.get_or_add(Vector2i(((at["pos"] as Vector2) / ON_ONE_SPOT).floor()), []) as Array).append(them.size())
				them.append([c["place"], at["pos"], c["act"]])
		for i in them.size():
			var q: Vector2 = them[i][1]
			var cell := Vector2i((q / ON_ONE_SPOT).floor())
			var alone := true
			for d in 9:
				alone = alone and (cells.get(cell + Vector2i(d % 3 - 1, d / 3 - 1), []) as Array).all(func(j: int) -> bool: return j == i or (them[j][1] as Vector2).distance_to(q) >= ON_ONE_SPOT)
			if not alone:
				on[them[i][0]] = int(on.get(them[i][0], 0)) + 1
		most = maxi(most, them.size())
		var hour := int(fposmod(float(sim.get("clock_min")) / 60.0, 24.0))
		var out: Array = them.filter(func(o: Array) -> bool: return o[2] == "SOCIALIZE")
		about[hour] = maxi(int(about.get(hour, 0)), them.size())
		company[hour] = maxi(int(company.get(hour, 0)), out.size())
		square[hour] = maxi(int(square.get(hour, 0)), out.filter(func(o: Array) -> bool: return o[0] == "er.square").size())
	ok("Erehwon's people each have a spot of their own, all day (at most %d stand in the open at once)" % most, on.is_empty() and most > 0, str(on))
	var by_day: Callable = func(n: Dictionary) -> Array: return range(8, 20).map(func(h: int) -> int: return n[h])
	ok("and there are people about by day", (by_day.call(about) as Array).min() >= 10, "hour by hour from 8: %s; for company %s; on the square %s" % [by_day.call(about), by_day.call(company), by_day.call(square)])


func _check_erewhon_sim() -> void:
	var sim: Node = er_scene.get("sim")
	ok("Erehwon sim layer active", sim != null)
	if sim == null:
		return
	_check_erewhon_day(sim)
	sim.call("tick_frame", 0.1, float(sim.get("clock_min")) / 1440.0, fposmod(float(sim.get("clock_min")) / 60.0, 24.0), Vector3(-310.0, -507.0, 145.0))
	var sm: Dictionary = sim.get("metrics")
	var rep: Dictionary = sim.call("get_ledger_report")
	ok("Erehwon population & nav clean (pop=%d, route_failures=%d)" % [int(sm.get("population", 0)), int(sm.get("route_failures", 0))],
		int(sm.get("population", 0)) >= 200 and int(sm.get("route_failures", 0)) == 0)
	ok("Erehwon goods + qud double-entry ledger closes cleanly", bool(rep.get("ok", false)) and float(rep.get("max_err", 99.0)) <= 0.05,
		"max_err=%.5f" % float(rep.get("max_err", 99.0)))
	ok("Pack-glyptodont caravans arrive/trade & keep >= 4.8 m headway",
		int(sm.get("caravan_arrivals", 0)) >= 1 and int(sm.get("caravan_trades", 0)) >= 1 and float(sm.get("min_glyptodont_sep", 0.0)) >= 4.8,
		"arr=%d trades=%d sep=%.2fm" % [int(sm.get("caravan_arrivals", 0)), int(sm.get("caravan_trades", 0)), float(sm.get("min_glyptodont_sep", 0.0))])
	ok("Lake Erehwon watercraft splines active", int(sm.get("watercraft_count", 0)) >= 6, "vessels=%d" % int(sm.get("watercraft_count", 0)))
	ok("Zero placeholder box NPCs", int(sm.get("box_npcs_vis", 0)) == 0)
	_check_erewhon_venues(sim)


## the Queue 3 systemic venues (er_town VENUE_LOTS + the laid envoys' court): each a laid lot drawn from the subset packs, a sim
## place of its venue kind, on dry ground clear of every other lot and way; negative: the same pieces' ordinary lots keep theirs
func _obb(L: Dictionary, grow: float) -> Array:
	var c := cos(float(L["ry"]))
	var s := sin(float(L["ry"]))
	var w := float(L["w"]) + grow
	var d := float(L["d"]) + grow
	var out: Array = []
	for uv: Vector2 in [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)]:
		out.append(Vector2(float(L["x"]) + uv.x * w * c + uv.y * d * s, float(L["z"]) - uv.x * w * s + uv.y * d * c))
	return out


func _obb_hit(a: Array, b: Array) -> bool:
	for poly: Array in [a, b]:
		for i in range(4):
			var e: Vector2 = (poly[(i + 1) % 4] as Vector2) - (poly[i] as Vector2)
			var ax := Vector2(-e.y, e.x)
			var a0 := INF
			var a1 := -INF
			var b0 := INF
			var b1 := -INF
			for p: Vector2 in a:
				a0 = minf(a0, ax.dot(p))
				a1 = maxf(a1, ax.dot(p))
			for p: Vector2 in b:
				b0 = minf(b0, ax.dot(p))
				b1 = maxf(b1, ax.dot(p))
			if a1 < b0 or b1 < a0:
				return false
	return true


func _check_erewhon_venues(sim: Node) -> void:
	var places: Dictionary = sim.get("places")
	var laid: Dictionary = sim.get("laid")
	var g: RefCounted = er_scene.get("ground")
	var want := {"er.lot.bonded": ["bonded_warehouse", "xa_harbour_warehouse"], "er.lot.divan": ["court", "xa_governor"], "er.lot.7": ["legation", "xa_cit_envoys"]}
	var lots_by_id := {}
	for L_v: Variant in (laid.get("lots", []) as Array):
		lots_by_id[str((L_v as Dictionary)["id"])] = L_v
	for vid: String in want.keys():
		var exp: Array = want[vid]
		var L: Dictionary = lots_by_id.get(vid, {})
		var p: Dictionary = places.get(vid, {})
		ok("Erehwon venue %s laid (%s) and a sim place of kind %s" % [vid, exp[1], exp[0]],
			str(L.get("key", "")) == exp[1] and str(p.get("kind", "")) == exp[0] and int(p.get("posts", 0)) > 0,
			"key=%s kind=%s posts=%d" % [str(L.get("key", "")), str(p.get("kind", "")), int(p.get("posts", 0))])
		if L.is_empty():
			continue
		var box: Array = _obb(L, 0.0)
		var hits: Array = []
		for o_v: Variant in (laid.get("lots", []) as Array):
			var O: Dictionary = o_v
			if str(O["id"]) != vid and _obb_hit(box, _obb(O, 0.0)):
				hits.append(str(O["id"]))
		var way_hit := 0
		for w_v: Variant in (laid.get("ways", []) as Array):
			var pts: Array = (w_v as Dictionary)["pts"]
			var hw := float((w_v as Dictionary)["w"]) * 0.5
			for corner: Vector2 in box + [Vector2(float(L["x"]), float(L["z"]))]:
				for k in range(pts.size() - 1):
					var a := Vector2(float(pts[k][0]), float(pts[k][1]))
					var b := Vector2(float(pts[k + 1][0]), float(pts[k + 1][1]))
					if Geometry2D.get_closest_point_to_segment(corner, a, b).distance_to(corner) < hw:
						way_hit += 1
		var lo := INF
		var hi := -INF
		for corner: Vector2 in box:
			var h := float(g.height_at(corner.x, corner.y))
			lo = minf(lo, h)
			hi = maxf(hi, h)
		print("  venue %s %s at (%.1f, %.1f) ry=%.2f %sx%s ground %.1f..%.1f" % [vid, str(L["key"]), float(L["x"]), float(L["z"]), float(L["ry"]), str(L["w"]), str(L["d"]), lo, hi])
		ok("Erehwon venue %s clear of other lots and ways, on dry ground" % vid, hits.is_empty() and way_hit == 0 and lo > -519.5 and hi - lo < 6.0,
			"hits=%s way_hits=%d ground=%.1f..%.1f" % [str(hits), way_hit, lo, hi])
	# negative: the ordinary lots of the same pieces are not venues
	ok("Erehwon venue roles stay on their lots (laid harbour warehouse / governor are not bonded / court)",
		str((places.get("er.lot.28", {}) as Dictionary).get("kind", "")) != "bonded_warehouse"
			and str((places.get("er.lot.35", {}) as Dictionary).get("kind", "")) != "court")


func _check_lake_towns() -> void:
	ok("Lake Town host instantiated cleanly", lt_scene != null)
	if lt_scene == null:
		return
	var lst: Dictionary = lt_scene.get("stats")
	ok("Lake Towns catalog contains all 21 towns (20 + great-isle)", int(lst.get("towns_in_catalog", 0)) == 21, "count=%d" % int(lst.get("towns_in_catalog", 0)))
	for tk: String in ["mouth", "cocoa", "dyer", "tea-terraces", "boatyard", "great-isle"]:
		var loaded := bool(lt_scene.call("load_town", tk))
		var s: Dictionary = lt_scene.get("stats")
		var trim := _count_trimesh(lt_scene)
		var lbls := _count_class(lt_scene, "Label3D")
		var extra_ok := true
		if tk == "great-isle":
			var adh: Node = lt_scene.find_child("AzureDreamHall", true, false)
			var adh_untex := _count_untextured_arch_meshes(adh)
			ok("Zero untextured StandardMaterial3D meshes in AzureDreamHall", adh != null and adh_untex == 0, "untextured=%d" % adh_untex)
			extra_ok = int(s.get("azure_cots", 0)) >= 16 and adh_untex == 0
		ok("Lake Town '%s' builds cleanly (kit=%d, massing=%d, craft=%d, cots=%d)" % [
			tk, int(s.get("kit_lots", 0)), int(s.get("massing_lots", 0)), int(s.get("watercraft_count", 0)), int(s.get("azure_cots", 0))],
			loaded and int(s.get("kit_lots", 0)) >= 18 and int(s.get("massing_lots", 0)) == 0 and int(s.get("watercraft_count", 0)) >= 3 and trim == 0 and lbls == 0 and extra_ok)


func _check_gallery() -> void:
	var curated: Dictionary = KratorGalleryNav.CURATED
	var has_er := curated.has("native:erewhon") and FileAccess.file_exists(str((curated["native:erewhon"] as Dictionary).get("scene", "")))
	var has_lt := curated.has("native:xanadu-lake-town") and FileAccess.file_exists(str((curated["native:xanadu-lake-town"] as Dictionary).get("scene", "")))
	ok("Gallery registers native:erewhon and native:xanadu-lake-town", has_er and has_lt)
