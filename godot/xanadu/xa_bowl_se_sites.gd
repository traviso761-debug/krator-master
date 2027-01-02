extends Node3D
## THE BOWL'S, THE SE OUTER WALL'S AND THE STALKER GATE'S STATIONS IN GREATER XANADU (2026-12-21; openworld/xanadu-sphere/
## PLAN-SE-EXPANSION.md). The biome testbed's seventeen stations of the three biomes the expansion took in (bowl-sedesert: the
## Bowl's salt lake, Jabal Solta's pans, the erg and kaluts, Mantis's green pocket, the Parabola apron, the rim steppe;
## seouterwall: the Godsgate's Bab al-Hawa and crest, the five highland tarns; stalker-gate: Lake Vapora, the Gatehouse, the
## North Col, the Snaky Defiles) are each built by the stations' OWN builder, called in place (godot/CLAUDE.md rule 8):
## catch_twins_bowl/bc_region_look.gd apply_station, the call the biome testbed makes, on the drawn ground through a sampler that
## reads the open world's region, as xanadu/xa_twins_sites.gd runs the Twins' and the Catch's.
## WHERE: each station at its pin (openworld/xanadu-sphere/se-expansion-pins.json: its page's site plus its box's centre, scale
## model 5.1 px), drawn by the expansion's bake (tools/bake_se_expansion.py: the drawn index's "se_expansion" pins, sphere frame).
## The look's origin is set so the box's centre falls on the drawn point; its content stands at 1:1 round it.
## WHAT IS LEFT OUT, and why: the builder's mid and far "cordilleran" massifs and peak ring (catch_twins_bowl/
## sw_mountain_relief.gd): they are its page's skyline, stood up round a page whose land ends at its box; in the open world the
## drawn ground is the mountains, and they would stand as walls of their own over it. SwMountainRelief.near_only keeps the near
## felsenmeer (seated on the sampler). The page's exported world (its ground and water, dressed by _dress_exported_world) is not
## handed over: an empty page root, as the Twins' sites do. No host sky: the builder's _sync_region_env reads a parent's `sky`,
## and this node has none, so the open world's air stays its own.
## Test: tests/xanadu_bowl_se_test.gd.

const BcRegionLook := preload("res://catch_twins_bowl/bc_region_look.gd")
const SwMountainRelief := preload("res://catch_twins_bowl/sw_mountain_relief.gd")
const SiteGate := preload("res://xanadu/xa_site_gate.gd")
const TESTBED := "res://data/biome-testbed/"
const BOWL := ["bowl", "jabal-solta", "erg-kaluts", "mantis", "parabola-apron", "steppe"]
const SEWALL := ["babalhawa", "crest", "gatetarn", "ambertarn", "mirrorscarp", "jadecrest", "coppertarn"]
const STALKER := ["vapora", "gatehouse", "north-col", "defiles"]
const KITS := {"bowl-sedesert": BOWL, "seouterwall": SEWALL, "stalker-gate": STALKER}
const WANT := ["stations", "setpieces", "cargo", "caravan_rigs", "trees", "fauna", "near_boulders"]


## the station's sampler on the open world's ground: station-local x, z (the look's frame) to the scene's by OFF
class RegionSampler extends "res://krator/biome_testbed_sampler.gd":
	var region: RefCounted = null
	var off := Vector2.ZERO
	var dy := 0.0

	func terrain_h(x: float, z: float) -> float:
		return float(region.call("height_at", x + off.x, z + off.y)) - dy

	func water_h(x: float, z: float) -> float:
		var L: Dictionary = region.call("lake_at", x + off.x, z + off.y)
		return float(L["level"]) - dy if not L.is_empty() else -1e9

	func slope_deg(x: float, z: float) -> float:
		var e := 2.0
		var gx := (terrain_h(x + e, z) - terrain_h(x - e, z)) / (2.0 * e)
		var gz := (terrain_h(x, z + e) - terrain_h(x, z - e)) / (2.0 * e)
		return rad_to_deg(atan(sqrt(gx * gx + gz * gz)))


var region: RefCounted = null
var looks := {}                        # station -> its look
var frames := {}                       # station -> {kit, origin (scene), drawn_point (scene), box (page frame), px}
var records: Array = []                # [G data] {station, kit, at (scene), px, stats}
var placed := {}                       # WANT kind -> count
var missing: Array = []                # stations with no pin, no drawn ground or no station data
var notes: Array = []
var defer := false                     # xanadu_open defer_stations: each look's build waits for the eye (xa_site_gate.gd BUILD)
var build_ms := {}                     # station -> its build, ms
var _first: Node3D = null              # the first look built: the later ones share its assets
var town_built := {}                   # station -> true where the town itself stands beside it: the station keeps its pond, plants and
                                       # beasts and leaves the houses and the town's set pieces to the town (xa_placed_sites_mount.gd)


func report() -> Dictionary:
	return {"want": WANT, "placed": placed, "missing": missing, "records": records, "notes": notes}


static func _station_meta(kit: String, sid: String) -> Dictionary:
	var p := TESTBED + kit + "/" + sid + "/station_meta.json"
	if not FileAccess.file_exists(p):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if d is Dictionary else {}


## the expansion's pins as the bake drew them (sphere frame), from the drawn index. [G data]
static func pins_of(p_region: RefCounted) -> Dictionary:
	var idx: Dictionary = p_region.get("idx") if p_region.get("idx") is Dictionary else {}
	return ((idx.get("se_expansion", {}) as Dictionary).get("pins", {})) as Dictionary


## every station's frame in the scene: its drawn point, its page box, its look's origin. [G data]
func frames_for(p_region: RefCounted) -> Dictionary:
	var out := {}
	var pins := pins_of(p_region)
	for kit: String in KITS.keys():
		for sid: String in (KITS[kit] as Array):
			var pin: Dictionary = pins.get("station:%s:%s" % [kit, sid], {})
			var meta := _station_meta(kit, sid)
			if pin.is_empty() or meta.is_empty() or not pin.has("drawn"):
				continue
			var dr: Array = pin["drawn"]
			var sc: Vector2 = p_region.call("sphere_to_scene", float(dr[0]), float(dr[1]))
			var b: Array = meta["box"]
			var bx := Vector4(float(b[0]), float(b[1]), float(b[2]), float(b[3]))
			var bc := Vector2(0.5 * (bx.x + bx.z), 0.5 * (bx.y + bx.w))
			out[sid] = {"kit": kit, "origin": sc - bc, "drawn_point": sc, "box": bx, "px": pin["px"]}
	return out


## before the rivers: the frames, and the stations' boxes kept from the open world's lowland plants where a station builds
## its own water's edge (the Bowl's lake shore, the tarns, Vapora)
## THE STATIONS' OWN SHELVES: a builder that sets pieces at a fixed page height (jadecrest's karst shore terrace, `j_top` 1.25 m
## in bc_region_look.gd, over its page's ground at 0) gets that terrace laid into the drawn ground (region.add_shape: flat
## within r_in, eased out by r_out) at the drawn ground's mean over the shelf, and its look stands dy up so the page height
## lands on it (the Twins' PAGE_GROUND way, with a flat page). Laid before the rivers (lay_grounds).
const SHELVES := {"jadecrest": {"at": Vector2(180.0, -555.0), "top": 1.25, "r_in": 70.0, "r_out": 170.0}}
var shapes := {}                       # station -> its shelf's shape id


func lay_grounds(p_region: RefCounted) -> void:
	region = p_region
	frames = frames_for(region)
	for sid: String in SHELVES.keys():
		if not frames.has(sid):
			continue
		var F: Dictionary = frames[sid]
		var G: Dictionary = SHELVES[sid]
		var o: Vector2 = F["origin"]
		var at: Vector2 = G["at"]
		var r_in: float = G["r_in"]
		var r_out: float = G["r_out"]
		var acc := 0.0
		var n := 0
		for i: int in 9:
			for k: int in 9:
				var q := at + Vector2(float(i) - 4.0, float(k) - 4.0) * (r_in / 4.0)
				if q.distance_to(at) > r_in:
					continue
				var hq := float(region.call("height_at", q.x + o.x, q.y + o.y))
				if is_finite(hq):
					acc += hq
					n += 1
		if n == 0:
			continue
		var top: float = G["top"]
		var dy := acc / float(n) - top
		F["dy"] = dy
		var cell := 4.0
		var nn := int(ceil(2.0 * r_out / cell)) + 1
		var H := PackedFloat32Array()
		var W := PackedFloat32Array()
		H.resize(nn * nn)
		W.resize(nn * nn)
		var gx0 := at.x - r_out
		var gz0 := at.y - r_out
		for j: int in nn:
			for i2: int in nn:
				var p := Vector2(gx0 + float(i2) * cell, gz0 + float(j) * cell)
				H[j * nn + i2] = dy + top
				W[j * nn + i2] = 1.0 - smoothstep(r_in, r_out, p.distance_to(at))
		shapes[sid] = region.call("add_shape", {"c": o, "ax": Vector2(1.0, 0.0), "az": Vector2(0.0, 1.0), "gx0": gx0, "gz0": gz0,
			"cell": cell, "nx": nn, "nz": nn, "H": H, "W": W, "id": "station:" + sid})
		notes.append("%s: its shelf laid at %.1f m (dy %.1f m)" % [sid, dy + top, dy])
	var keeps: Variant = region.get("site_keeps")
	for sid: String in frames.keys():
		var F: Dictionary = frames[sid]
		if keeps is Array and str(F["kit"]) != "bowl-sedesert":
			var dp: Vector2 = F["drawn_point"]
			(keeps as Array).append(Vector3(dp.x, dp.y, 90.0))
	if frames.size() < BOWL.size() + SEWALL.size() + STALKER.size():
		notes.append("%d of %d stations have a pin and station data (the expansion's bake merged? se_expansion.pins)" % [
			frames.size(), BOWL.size() + SEWALL.size() + STALKER.size()])


## the builders, on the finished ground. only: station ids to build (empty: all)
func place(p_region: RefCounted, only: Array = []) -> void:
	region = p_region
	if frames.is_empty():
		frames = frames_for(region)
	for k: String in WANT:
		placed[k] = 0
	for kit: String in KITS.keys():
		for sid: String in (KITS[kit] as Array):
			if not only.is_empty() and not only.has(sid):
				continue
			if not frames.has(sid):
				missing.append(sid)
				continue
			var F: Dictionary = frames[sid]
			var o: Vector2 = F["origin"]
			var dp: Vector2 = F["drawn_point"]
			var hg := float(region.call("height_at", dp.x, dp.y))
			if not is_finite(hg):
				missing.append(sid)
				notes.append("%s: no drawn ground at its pin" % sid)
				continue
			var look: Node3D = BcRegionLook.new()
			look.name = "BowlSE_" + sid
			var dy: float = F.get("dy", 0.0)
			look.position = Vector3(o.x, dy, o.y)
			add_child(look)
			var smp := RegionSampler.new()
			smp.region = region
			smp.off = o
			smp.dy = dy
			smp.biome_id = kit
			smp.station_id = sid
			smp.core_box = F["box"]
			looks[sid] = look
			var rec := {"station": sid, "kit": kit, "at": [dp.x, hg, dp.y], "px": F["px"], "stats": {}}
			records.append(rec)
			placed["stations"] += 1
			# Defer all distant stations via SiteGate when defer is enabled (the first station entering within BUILD
			# populates _first and shares assets to later stations; headless tests run with defer == false)
			if defer:
				SiteGate.register_deferred(look, smp.core_box, _build_look.bind(look, sid, kit, smp, rec))
			else:
				SiteGate.register(look, smp.core_box)
				_build_look(look, sid, kit, smp, rec)
	set_process(true)


## a station's own build (bc_region_look.gd apply_station) on its placed look: in place, or when the gate first finds the eye
## near it (defer), as xa_twins_sites.gd does
func _build_look(look: Node3D, sid: String, kit: String, smp: RegionSampler, rec: Dictionary) -> void:
	var t0 := Time.get_ticks_msec()
	# the near felsenmeer only (the module's docstring), and the shared assets of the first look
	var relief: RefCounted = SwMountainRelief.new()
	relief.set("near_only", true)
	look.set("_mtn_relief", relief)
	if _first != null:
		_share_assets(_first, look)
	var empty := Node3D.new()
	empty.name = "EmptyPage"
	look.add_child(empty)
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	look.set_meta("town_built", bool(town_built.get(sid, false)))
	var stats: Dictionary = look.call("apply_station", kit, sid, empty, smp, cam)
	empty.queue_free()
	if _first == null:
		_first = look
	rec["stats"] = stats
	placed["setpieces"] += int(stats.get("compounds_placed", 0)) + int(stats.get("hero_stations_placed", 0))
	placed["cargo"] += int(stats.get("cargo_clusters", 0))
	placed["caravan_rigs"] += int(stats.get("caravan_rigs", 0))
	placed["trees"] += int(stats.get("trees_placed", 0))
	placed["fauna"] += int(stats.get("fauna_total", 0))
	placed["near_boulders"] += int(stats.get("mountain_near_boulders", 0))
	build_ms[sid] = Time.get_ticks_msec() - t0
	if defer:
		print("[stations] %s built in %d ms" % [sid, build_ms[sid]])


## the builder's shared assets from the first look (its flora prototypes, dressed; its materials and texture cache), so each
## later look skips building them (its _ensure_shared_assets skips them once _flora_ready is set)
func _share_assets(src: Node3D, dst: Node3D) -> void:
	for k: String in ["_flora_protos", "_flora_by_species", "_flora_mats", "_pbr_mats", "_tex_cache"]:
		dst.set(k, src.get(k))
	dst.set("_flora_ready", true)


## the stations' living things step on the camera (each look's _process reads the camera it was given)
func _process(_dt: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	for look_v: Variant in looks.values():
		var look := look_v as Node3D
		if look.get("_active_cam") != cam:
			look.set("_active_cam", cam)


## the stations' elements a test seats: [station, node name, local position (look frame), the look, node] for every set piece,
## vernacular compound, cargo stage and hero rig the builder put on its root, and the near felsenmeer's groups
func elements() -> Array:
	var out: Array = []
	for sid: String in looks.keys():
		var look: Node3D = looks[sid]
		var root := look.get_node_or_null("BowlAndMountainCaravansPass") as Node3D
		if root == null:
			continue
		for ch: Node in root.get_children():
			var n3 := ch as Node3D
			if n3 == null:
				continue
			var nm := str(n3.name)
			if nm.begins_with("Setpiece_") or nm.begins_with("TradeCargoStage") or nm.begins_with("Vernacular") or n3 is KratorHeroStationRig:
				out.append([sid, nm, n3.position, look, n3])
	return out


## the mid and far massifs left in any look (near_only): none expected. [G data]
func massifs_left() -> int:
	var n := 0
	for look_v: Variant in looks.values():
		for ch: Node in (look_v as Node).find_children("*", "Node3D", true, false):
			var nm := str(ch.name)
			if nm.begins_with("CordilleranRange_") or nm.begins_with("MountainMassif_") or nm == "FarCordilleranPeakRing":
				n += 1
	return n
