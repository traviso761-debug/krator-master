extends SceneTree
## A band that has pitched its camp ties its beast up beside it. In Girder and Mav's Refuge the tether lay 6.4 and 6.2 m to the left of the
## pad's middle, and 5.8 m to the left stands the band's side tent: until 2026-12-25 the beasts tied up on their campgrounds stood in that
## tent. The second mounts of eight of the ten flyer bands of Mav's Refuge stood in or over a tent of their band; in Pinnacle Rock five beasts
## stood in houses, and one had its head in a tent.
## Here what is drawn of each beast is held against the tents, the houses and the camps of the others, as the towns start and with every band
## at home; and then every band of the roster camps on every pad. On the two campgrounds the whole room of a beast is looked at
## (KTownStanding.MOUNT), the ways there too. The towns run in their own scenes; two at a time in lanes:
##   godot --headless --path godot --script res://tests/tied_beasts_test.gd [-- --town=girder]
## They need the kit packs of their houses and tents (tools/kit_pack.py --export-glb <kit> --out godot/data/kits): beast-riders, dalab, girder,
## iziz-vernacular, locus, mavs-refuge and tents. Pinnacle Rock has some of its houses in other variants than the first: beast-riders and girder
## with --variants 12, or those are drawn, and looked at here, in their first one, which may be smaller

const KTownStanding := preload("res://krator/sim/town/ktown_standing.gd")
const TOWNS := {"girder": "res://girder.tscn", "mavs_refuge": "res://mavs_refuge.tscn", "pinnacle_rock": "res://pinnacle_rock.tscn"}
const CAMPGROUNDS := ["girder", "mavs_refuge"]      # pads in a ring, and one way in for all of them
const TIED := ["claiming_setup", "pitched", "striking_boarding"]
const PEG := 0.6              # a tent's peg or rope lower than this a beast steps over
const LEVEL := 4.0            # what is farther up or down than this is on another deck
const HALF := KTownStanding.BEAST.x / 2.0       # so far to each side of its line a beast on the road reaches
const BESIDE := 4.0           # the handler works no farther from the beast's room than this

var fails := 0
var scene: Node
var sim: Node
var camp: Node
var slots: Array
var space: PhysicsDirectSpaceState3D


func ok(label: String, cond: bool, detail: String) -> void:
	print("  %s  %s  (%s)" % ["ok  " if cond else "FAIL", label, detail])
	if not cond:
		fails += 1


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var one := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--town="):
			one = a.trim_prefix("--town=")
	for town: String in TOWNS:
		if one == "" or one == town:
			print("== ", town)
			await _town(town)
	print("%d fails" % fails)
	quit(1 if fails > 0 else 0)


func _town(town: String) -> void:
	scene = (load(TOWNS[town]) as PackedScene).instantiate()
	root.add_child(scene)
	scene.set_process(false)
	scene.set_physics_process(false)
	await _settle()
	sim = scene.get("sim_layer")
	camp = scene.get("nomad_camp")
	slots = camp.get("slots")
	space = (scene as Node3D).get_world_3d().direct_space_state

	_houses()
	_tied_well("at the start", _faults())
	camp.call("set_war_muster", true)
	await _settle()
	_tied_well("with every band at home", _faults())
	_negatives()

	var pads := slots.filter(func(s: Dictionary) -> bool: return s["berth_kind"] == "moot_ground")
	if town in CAMPGROUNDS:
		_ways_in(pads)
		_people(pads)
	await _every_band(pads, town in CAMPGROUNDS)
	scene.free()


## (the colliders of what was built or pitched are there from now on)
func _settle() -> void:
	await process_frame
	await physics_frame
	await physics_frame


## a house whose kit pack is not there is drawn as a plain box without walls: a beast in it would not be found
func _houses() -> void:
	var out := scene.find_children("MassingFallback", "", true, false).map(func(b: Node) -> String:
		var r: Dictionary = b.get_parent().get_meta("report")
		return "%d houses, packs not there: %s" % [r["massing_lots"], r["missing_kits"]])
	ok("every house has its walls", out.is_empty(), "; ".join(out) if not out.is_empty() else "no plain boxes")


func _tied_well(when: String, f: Dictionary) -> void:
	ok("%s no tied beast is in a tent, a house or anything else that is solid" % when, f["n"] > 4 and f["solid"].is_empty(), "%d of %d %s" % [f["solid"].size(), f["n"], str(f["solid"]).left(300)])
	ok("%s none is over its own tents, fire or cargo, nor in the camp of another band" % when, f["camps"] > 4 and f["camp"].is_empty(), "%d of %d %s" % [f["camp"].size(), f["n"], str(f["camp"]).left(300)])


## what the beasts that are tied up stand in: each with its band's pad and the things
func _faults() -> Dictionary:
	var r := {"n": 0, "camps": 0, "solid": {}, "camp": {}}
	var here := slots.filter(func(s: Dictionary) -> bool: return s["state"] in TIED)
	var camps := here.map(_camp)
	r["camps"] = camps.filter(func(c: Dictionary) -> bool: return c["all of it"].size() > 2).size()
	for s: Dictionary in here:
		for i: int in s["beast_roots"].size():
			var beast: Node3D = s["beast_roots"][i]
			var body := _drawn(beast)
			var id := "pad %d %s %d" % [s["pad_idx"], s["band"]["beast"], i]
			r["n"] += 1
			var solid := _solid(beast.global_transform, body)
			if not solid.is_empty():
				r["solid"][id] = solid
			var in_camp := _in_camps(_outline(beast.global_transform, body), beast.global_position.y, s, here, camps)
			if not in_camp.is_empty():
				r["camp"][id] = in_camp
	return r


## the band's own tents, fire and cargo, and the camps of the others, that this piece of ground is in
func _in_camps(area: PackedVector2Array, y: float, own: Dictionary, here: Array, camps: Array) -> PackedStringArray:
	var out := PackedStringArray()
	for i: int in here.size():
		if absf(here[i]["pad_pos"].y - y) > LEVEL:
			continue
		if here[i] != own:
			if _meet(area, camps[i]["all of it"]):
				out.append("the camp on pad %d" % here[i]["pad_idx"])
			continue
		for part: String in camps[i]:
			if part != "all of it" and _meet(area, camps[i][part]):
				out.append(part)
	return out


## a band's camp from above: each tent (without its pegs), the fire, the cargo and the ground all round them
func _camp(s: Dictionary) -> Dictionary:
	var out := {}
	for k: String in ["brazier_node", "cargo_holder"]:
		if s[k] != null and _drawn(s[k]).has_surface():
			out[k] = _outline(s[k].global_transform, _drawn(s[k]))
	for k: String in ["main_tent_node", "side_tent_node", "external_tent_node"]:
		if s.get(k) != null:
			for c: CollisionShape3D in s[k].find_children("*", "CollisionShape3D", true, false):
				if c.is_visible_in_tree():
					out["%s %d" % [k, out.size()]] = _tent(c)
	var all := PackedVector2Array()
	for part: String in out:
		all.append_array(out[part])
	out["all of it"] = Geometry2D.convex_hull(all) if all.size() > 2 else all
	return out


func _tent(c: CollisionShape3D) -> PackedVector2Array:
	var points := PackedVector2Array()
	for v: Vector3 in (c.shape as ConcavePolygonShape3D).get_faces():
		if v.y > PEG:
			points.append(Vector2(v.x, v.z))
	var out := PackedVector2Array()
	for p: Vector2 in Geometry2D.convex_hull(points):
		out.append(_flat(c.global_transform * Vector3(p.x, 0, p.y)))
	return out


## the box of what is drawn of this, as the node stands
func _drawn(node: Node3D) -> AABB:
	var box := AABB()
	for m: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		if m.is_visible_in_tree():
			var part := node.global_transform.affine_inverse() * m.global_transform * m.get_aabb()
			box = box.merge(part) if box.has_surface() else part
	return box


func _outline(at: Transform3D, box: AABB) -> PackedVector2Array:
	var out := PackedVector2Array()
	for c: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
		var p := at * (box.position + box.size * Vector3(c.x, 0, c.y))
		out.append(Vector2(p.x, p.z))
	return out


func _meet(a: PackedVector2Array, b: PackedVector2Array) -> bool:
	return a.size() > 2 and b.size() > 2 and not Geometry2D.intersect_polygons(a, b).is_empty()


## the solid things this box reaches into, and the tent or the house its middle is in: they are hollow, whoever is wholly inside touches no wall
func _solid(at: Transform3D, box: AABB) -> PackedStringArray:
	var middle := box.get_center()
	var out := _touched(at, AABB(box.position + Vector3(0, PEG, 0), box.size - Vector3(0, PEG, 0)), false)
	for name: String in _touched(at, AABB(Vector3(middle.x - 0.1, -1.2, middle.z - 0.1), Vector3(0.2, 12.0, 0.2)), true):
		if not name in out:
			out.append(name)
	return out


func _touched(at: Transform3D, box: AABB, buildings_only: bool) -> PackedStringArray:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = BoxShape3D.new()
	q.shape.size = box.size
	q.transform = at * Transform3D(Basis.IDENTITY, box.get_center())
	var out := PackedStringArray()
	for h: Dictionary in space.intersect_shape(q):
		var name := "/".join(str(scene.get_path_to(h["collider"])).split("/").slice(-3))
		if not name in out and (not buildings_only or name.ends_with("KitBuildingsStaticBody")):
			out.append(name)
	return out


## the arriving band ends its walk where its beast is tied up: it is not put there. The ground there is as high as the layout took it to be
func _ways_in(pads: Array) -> void:
	var off := pads.map(func(s: Dictionary) -> float: return s["approach_poly"][-1].distance_to(_flat(s["mount_tether_pos"])))
	ok("every way in ends at the tether", off.max() < 0.05, "%.2f m from it at most" % off.max())
	var up := pads.map(func(s: Dictionary) -> float: return absf(s["mount_tether_pos"].y - camp.get("layout").terrain_h(s["mount_tether_pos"].x, s["mount_tether_pos"].z)))
	ok("every tether is on the ground", up.max() < 0.05, "%.2f m off it at most" % up.max())


## the band's handler works beside the beast, and nobody of the band has a place in its room
func _people(pads: Array) -> void:
	var in_it := {}
	var farthest := 0.0
	var n := 0
	for s: Dictionary in pads:
		var room := _outline(_tether(s), _room())
		var spots := {"the envoy": s["pad_pos"] + Vector3(0, 0, 6.6).rotated(Vector3.UP, s["pad_yaw"])}
		for c: Dictionary in sim.get("nomad_members"):
			if c["slot_idx"] == s["pad_idx"]:
				n += 1
				for k: String in ["work_pos", "work_pos_b", "social_pos"]:
					spots["%s %s" % [c["id"], k]] = c[k]
				if c["member_role_idx"] == 1:
					var local := _tether(s).affine_inverse() * (c["work_pos"] as Vector3)
					farthest = maxf(farthest, maxf(absf(local.x) - _room().end.x, absf(local.z) - _room().end.z))
		for id: String in spots:
			if Geometry2D.is_point_in_polygon(_flat(spots[id]), room):
				in_it[id] = spots[id]
	ok("nobody of a band has a place in the room of its beast", n == 4 * pads.size() and in_it.is_empty(), "%d of %d people %s" % [in_it.size(), n, str(in_it).left(200)])
	ok("every handler works beside the beast", farthest < BESIDE, "%.1f m from its room at most" % farthest)


## whichever band comes, and to whichever pad
func _every_band(pads: Array, whole_room: bool) -> void:
	var solid := {}
	var in_camp := {}
	var crowded := {}
	var roster: Array = camp.get("GROUND_BAND_ROSTER") if camp.get("GROUND_BAND_ROSTER") != null else camp.get("MOOT_BAND_ROSTER")
	for band: Dictionary in roster:
		for s: Dictionary in pads:
			s["band"] = band.duplicate(true)
			camp.call("_rebuild_slot_tents_and_cargo", s)
		await _settle()
		var f := _faults()
		solid.merge(f["solid"])
		in_camp.merge(f["camp"])
		if whole_room:
			var camps := pads.map(_camp)
			for s: Dictionary in pads:
				var what := _crowded(s, pads, camps)
				if not what.is_empty():
					crowded["%s on pad %d" % [band["tent_main"], s["pad_idx"]]] = what
	var tried := "%d bands on %d pads" % [roster.size(), pads.size()]
	ok("whichever band comes no tied beast is in a tent, a house or anything else that is solid", solid.is_empty(), "%s, %d %s" % [tried, solid.size(), str(solid).left(300)])
	ok("whichever band comes none is over its own tents, fire or cargo, nor in the camp of another band", in_camp.is_empty(), "%s, %d %s" % [tried, in_camp.size(), str(in_camp).left(300)])
	if whole_room:
		ok("whichever band comes its beast has all its room there", crowded.is_empty(), "%s, %d %s" % [tried, crowded.size(), str(crowded).left(300)])
		var s: Dictionary = pads[0]
		var was: Vector3 = s["mount_tether_pos"]
		s["mount_tether_pos"] = s["pad_pos"] + Vector3(-6.3, 0, 0).rotated(Vector3.UP, s["pad_yaw"])
		var what := _crowded(s, pads, pads.map(_camp))
		ok("NEG the room where it was, to the left of the tent, is found crowded", str(what).contains("SideTent"), str(what))
		s["mount_tether_pos"] = was


## what is in the room of the beast on this pad: something solid, a camp, the road of a caravan, the way in of a band (its own but for the last
## few steps, which are to the tether)
func _crowded(s: Dictionary, pads: Array, camps: Array) -> PackedStringArray:
	var room := _outline(_tether(s), _room())
	var out := _solid(_tether(s), _room())
	out.append_array(_in_camps(room, s["mount_tether_pos"].y, s, pads, camps))
	for c: Dictionary in sim.get("convoys"):
		if _crosses(c["poly"], room):
			out.append("the road of a caravan")
	for o: Dictionary in pads:
		if _crosses(o["approach_poly"].slice(0, -1) if o == s else o["approach_poly"], room):
			out.append("the way in to pad %d" % o["pad_idx"])
	return out


func _crosses(line: PackedVector2Array, area: PackedVector2Array) -> bool:
	return not Geometry2D.intersect_polyline_with_polygon(line, Geometry2D.offset_polygon(area, HALF)[0]).is_empty()


func _tether(s: Dictionary) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, s["pad_yaw"]), s["mount_tether_pos"])


func _room() -> AABB:
	return AABB(Vector3(-0.5, 0, -0.5) * KTownStanding.MOUNT, KTownStanding.MOUNT)


func _flat(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


## the same look finds a beast that is put into the side tent, one in the middle of a house, where it touches no wall, and one at the fire of
## another band
func _negatives() -> void:
	var grounded := slots.filter(func(s: Dictionary) -> bool: return s["berth_kind"] == "moot_ground")
	var s: Dictionary = grounded[0]
	var beast: Node3D = s["beast_roots"][0]
	var id := "pad %d %s 0" % [s["pad_idx"], s["band"]["beast"]]
	var was := beast.global_transform
	var tent: CollisionShape3D = s["side_tent_node"].find_children("*", "CollisionShape3D", true, false)[0]
	beast.global_position = tent.global_position
	ok("NEG a beast in the side tent is found", str(_faults()["solid"].get(id)).contains("SideTent"), str(_faults()["solid"].get(id)))
	beast.global_transform = was
	var house: CollisionShape3D = null
	for b: Node in scene.find_children("KitBuildingsStaticBody", "StaticBody3D", true, false):
		if not camp.is_ancestor_of(b):
			for c: CollisionShape3D in b.find_children("*", "CollisionShape3D", true, false):
				if house == null or _broad(c) > _broad(house):
					house = c
	if house == null:
		ok("NEG a beast in the middle of a house is found", false, "no house here has its walls: their packs are not there")
	else:
		beast.global_transform = Transform3D(house.global_basis.orthonormalized(), house.global_transform * (house.shape.get_debug_mesh().get_aabb().get_center() * Vector3(1, 0, 1)))
		ok("NEG a beast in the middle of a house is found", not _faults()["solid"].get(id, []).is_empty(), "%.0f m broad %s" % [_broad(house), _faults()["solid"].get(id)])
	beast.global_transform = was
	beast.global_position = grounded[1]["brazier_node"].global_position
	ok("NEG a beast at the fire of another band is found", str(_faults()["camp"].get(id)).contains("the camp on pad %d" % grounded[1]["pad_idx"]), str(_faults()["camp"].get(id)))
	beast.global_transform = was


func _broad(c: CollisionShape3D) -> float:
	var size := c.shape.get_debug_mesh().get_aabb().size
	return minf(size.x, size.z)
