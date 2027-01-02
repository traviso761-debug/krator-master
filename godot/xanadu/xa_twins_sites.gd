extends Node3D
## THE TWINS' AND THE CATCH'S STATIONS IN THE XANADU SPHERE (2026-12-14). Each of the biome testbed's twelve Twins stations (Route A,
## Route B, the traps, the Rime Twin) and nine Catch stations (the five oases of the Four Tongues, the salt pans, the sand sea, the
## White Dragon Mounds, the gills' candles) is built by the station's OWN builder, called in place (godot/CLAUDE.md rule 8):
## catch_twins_bowl/tw_station_look.gd and ct_station_look.gd apply_station, the same call the biome testbed makes, here on the
## drawn ground through a sampler that reads the open world's region (RegionSampler: terrain_h is region.height_at, water_h its
## lakes), as xanadu/xa_godshearth_sites.gd runs God's Hearth's.
## WHERE: each station on its own site, as the world map draws it (bake_biome_mask.py --biome=twins / "the catch": a station's
## site is its page's site plus its box's centre, the oases at their own pins; the drawn points are in the masks' json). The
## station's frame is its page's (metres from the page's site); the look's origin is set so the box's centre falls on the drawn
## point, and its content stands at 1:1 round it, as the towns do.
## THE PAGE'S OWN GROUND, where a station's builder holds absolute heights (its page's landforms: Route A's collapse trench into
## tube A2 and the First Skylight Break, the Red Cistern's collapse pit with its lava pond, the Tally Hall's tube): the page's
## ground (the station's world.json grid, 4 m) is laid into the drawn ground round the station's hero point
## (region.add_shape: full within PAGE_GROUND's r_in, eased out by r_out), lifted by dy, the drawn ground less the page's round
## that rim, so the page's trench or pit is cut into the drawn ground and every height the builder names stands where it stood
## over its own ground. The look stands dy up and its sampler reads the drawn ground less dy: what the builder seats on the
## sampler stands on the drawn ground, what it places by height keeps its height over the page's ground. Laid before the
## rivers (lay_grounds); the builders run on the finished ground (place).
## What the open world adds: an empty page root (the station's page items and water belong to the page's own ground: only what
## the station builds from its sampler is drawn); its shared assets (flora prototypes, materials) built once per builder and
## handed to the others; no host sky (the stations' _sync_*_env would each set the open world's fog and light every frame: the
## open world's air is its own). No lighter copy is written.
## Test: tests/xanadu_twins_test.gd.

const TwStationLook := preload("res://catch_twins_bowl/tw_station_look.gd")
const CtStationLook := preload("res://catch_twins_bowl/ct_station_look.gd")
const SiteGate := preload("res://xanadu/xa_site_gate.gd")
const TESTBED := "res://data/biome-testbed/"
const MASKS := {"twins": "res://data/xanadu-sphere/biomes/twins.json", "catch": "res://data/xanadu-sphere/biomes/the_catch.json"}
const TWINS := ["route-a-choke-portal", "route-a-first-breath", "route-a-tally-hall", "route-a-north-arch", "route-b-sinter-gate",
	"route-b-mud-kettle", "route-b-brazier", "route-b-brimstone-tarn", "route-b-catch-lookout", "trap-red-cistern",
	"trap-shroud-vale", "erebus-rime-twin"]
const CATCH := ["kolli", "arfwai", "stair", "bitta", "lasso", "salt-al-ban", "sand-sea", "white-dragon", "gills-candles"]
## the stations whose builder places by its page's heights: the hero point (page frame), the page ground's full and eased radii
const PAGE_GROUND := {
	"route-a-choke-portal": {"at": Vector2(1558.0, -784.2), "r_in": 70.0, "r_out": 130.0},
	"route-a-first-breath": {"at": Vector2(-1565.2, 782.6), "r_in": 60.0, "r_out": 120.0},
	"route-a-tally-hall": {"at": Vector2(-1860.0, 1060.0), "r_in": 60.0, "r_out": 80.0},
	"trap-red-cistern": {"at": Vector2(-10.0, -10.0), "r_in": 75.0, "r_out": 140.0},
}
const POND_KEEP := {                          # station -> Array[Vector3(x, z page frame, r)]: no lowland open-world plants
	"route-b-sinter-gate": [Vector3(-166.0, -22.0, 60.0)],
	"route-b-mud-kettle": [Vector3(224.0, 214.0, 65.0)],
	"route-b-brazier": [Vector3(46.0, -30.0, 72.0)],
	"route-b-brimstone-tarn": [Vector3(-210.0, -174.0, 58.0)],
	"route-b-catch-lookout": [Vector3(24.0, -22.0, 62.0)],
	"trap-red-cistern": [Vector3(-10.0, -10.0, 68.0)],
	"trap-shroud-vale": [Vector3(-730.0, -1860.0, 95.0), Vector3(-532.0, -1956.0, 48.0)],
	"erebus-rime-twin": [Vector3(196.0, -158.0, 115.0)],
}
const WANT := ["stations", "setpieces", "cargo", "caravan_rigs", "trees", "fauna"]


## the station's sampler on the open world's ground: station-local x, z (the look's frame) to the scene's by OFF, heights less DY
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
var frames := {}                       # station -> {kit, origin (scene, Vector2), dy, box (Vector4, page frame), drawn (sphere)}
var shapes := {}                       # station -> the add_shape record laid for it
var records: Array = []                # [G data] {station, kit, at (scene), dy, stats}
var placed := {}                       # WANT kind -> count
var missing: Array = []                # stations with no drawn point or no station data
var notes: Array = []
var defer := false                     # xanadu_open defer_stations: each look's build waits for the eye (xa_site_gate.gd BUILD)
var build_ms := {}                     # station -> its build's ms (apply_station), as it ran
var _first := {}                       # kit -> the first look built (its shared assets)

## a station's look built (in place, or late when deferred): the tubes dress the enclosed ones on it
signal station_built(sid: String, look: Node3D)


func report() -> Dictionary:
	return {"want": WANT, "placed": placed, "missing": missing, "records": records, "notes": notes}


static func _station_meta(kit: String, sid: String) -> Dictionary:
	var p := TESTBED + kit + "/" + sid + "/station_meta.json"
	if not FileAccess.file_exists(p):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if d is Dictionary else {}


## every station's frame in the scene: its drawn point (the mask's json), its page box, its look's origin. [G data]
func frames_for(p_region: RefCounted) -> Dictionary:
	var out := {}
	for kit: String in ["twins", "catch"]:
		var mp: String = MASKS[kit]
		if not FileAccess.file_exists(mp):
			continue
		var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(mp))
		var st: Dictionary = doc.get("stations", {})
		for sid: String in (TWINS if kit == "twins" else CATCH):
			var meta := _station_meta(kit, sid)
			if not st.has(sid) or meta.is_empty():
				continue
			var dr: Array = (st[sid] as Dictionary)["drawn"]
			var sc: Vector2 = p_region.call("sphere_to_scene", float(dr[0]), float(dr[1]))
			var b: Array = meta["box"]
			var bx := Vector4(float(b[0]), float(b[1]), float(b[2]), float(b[3]))
			var bc := Vector2(0.5 * (bx.x + bx.z), 0.5 * (bx.y + bx.w))
			out[sid] = {"kit": kit, "origin": sc - bc, "drawn_point": sc, "box": bx, "dy": 0.0, "px": (st[sid] as Dictionary)["px"]}
	return out


## THE PAGES' GROUND (before the rivers): for each PAGE_GROUND station, its page's grid laid into the drawn ground round its hero
## point, lifted by dy (the drawn ground less the page's, averaged round the rim)
func lay_grounds(p_region: RefCounted) -> void:
	region = p_region
	frames = frames_for(region)
	# the stations' own ponds & volcanic/alpine focal areas the open world's lowland plants keep off
	for sid: String in POND_KEEP.keys():
		if frames.has(sid):
			var o2: Vector2 = frames[sid]["origin"]
			for pk: Vector3 in (POND_KEEP[sid] as Array):
				(region.get("site_keeps") as Array).append(Vector3(o2.x + pk.x, o2.y + pk.y, pk.z))
	for sid: String in PAGE_GROUND.keys():
		if not frames.has(sid):
			continue
		var F: Dictionary = frames[sid]
		var smp: RefCounted = load("res://krator/biome_testbed_sampler.gd").new()
		smp.call("setup", {"id": F["kit"]}, {"id": sid, "box": [F["box"].x, F["box"].y, F["box"].z, F["box"].w]}, null,
			TESTBED + str(F["kit"]) + "/" + sid + "/world.json", TESTBED + str(F["kit"]) + "/" + sid + "/far_terrain.json")
		if int(smp.get("c_nx")) < 2:
			notes.append("%s: no page ground (world.json); its heights are the page's, unseated" % sid)
			continue
		var G: Dictionary = PAGE_GROUND[sid]
		var at: Vector2 = G["at"]
		var r_in: float = G["r_in"]
		var r_out: float = G["r_out"]
		var o: Vector2 = F["origin"]
		# dy: the drawn ground less the page's, round the eased band's outer half (where the drawn ground takes over)
		var acc := 0.0
		var n := 0
		for i: int in 48:
			var a := TAU * float(i) / 48.0
			for rr: float in [lerpf(r_in, r_out, 0.6), r_out]:
				var q := at + Vector2(cos(a), sin(a)) * rr
				var hp := float(smp.call("terrain_h", q.x, q.y))
				if not is_finite(hp):
					continue
				acc += float(region.call("height_at", q.x + o.x, q.y + o.y)) - hp
				n += 1
		var dy := acc / float(maxi(n, 1))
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
				var hp2 := float(smp.call("terrain_h", p.x, p.y))
				var d := p.distance_to(at)
				var w := 1.0 - smoothstep(r_in, r_out, d)
				if not is_finite(hp2):
					w = 0.0
					hp2 = 0.0
				H[j * nn + i2] = hp2 + dy
				W[j * nn + i2] = w
		shapes[sid] = region.call("add_shape", {"c": o, "ax": Vector2(1.0, 0.0), "az": Vector2(0.0, 1.0), "gx0": gx0, "gz0": gz0,
			"cell": cell, "nx": nn, "nz": nn, "H": H, "W": W, "id": "station:" + sid})
		notes.append("%s: its page's ground laid round its hero point (%.0f/%.0f m), dy %.1f m" % [sid, r_in, r_out, dy])


## the builders, on the finished ground. only: station ids to build (empty: all)
func place(p_region: RefCounted, only: Array = []) -> void:
	region = p_region
	if frames.is_empty():
		frames = frames_for(region)
	for k: String in WANT:
		placed[k] = 0
	for sid: String in TWINS + CATCH:
		if not only.is_empty() and not only.has(sid):
			continue
		if not frames.has(sid):
			missing.append(sid)
			continue
		var F: Dictionary = frames[sid]
		var kit: String = F["kit"]
		var o: Vector2 = F["origin"]
		var dy: float = F["dy"]
		var look: Node3D = (TwStationLook if kit == "twins" else CtStationLook).new()
		look.name = ("Twins_" if kit == "twins" else "Catch_") + sid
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
		var dp: Vector2 = F["drawn_point"]
		var rec := {"station": sid, "kit": kit, "at": [dp.x, float(region.call("height_at", dp.x, dp.y)), dp.y], "dy": dy,
			"px": F["px"], "stats": {}}
		records.append(rec)
		placed["stations"] += 1
		# Defer all distant stations via SiteGate when defer is enabled (the first station entering within BUILD
		# populates _first[kit] and shares assets to later stations; headless tests run with defer == false)
		if defer:
			SiteGate.register_deferred(look, smp.core_box, _build_look.bind(look, sid, kit, smp, rec))
		else:
			SiteGate.register(look, smp.core_box)
			_build_look(look, sid, kit, smp, rec)
	set_process(true)


## a station's own build (tw/ct_station_look.gd apply_station) on its placed look: in place, or when the gate first finds the eye
## near it (defer)
func _build_look(look: Node3D, sid: String, kit: String, smp: RegionSampler, rec: Dictionary) -> void:
	var t0 := Time.get_ticks_msec()
	if _first.has(kit):
		_share_assets(_first[kit], look)
	var empty := Node3D.new()
	empty.name = "EmptyPage"
	look.add_child(empty)
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	var stats: Dictionary = look.call("apply_station", sid, empty, smp, cam)
	empty.queue_free()
	if not _first.has(kit):
		_first[kit] = look
	rec["stats"] = stats
	placed["setpieces"] += int(stats.get("compounds_placed", 0)) + int(stats.get("hero_stations_placed", 0))
	placed["cargo"] += int(stats.get("cargo_clusters", 0))
	placed["caravan_rigs"] += int(stats.get("caravan_rigs", 0))
	placed["trees"] += int(stats.get("trees_placed", 0))
	placed["fauna"] += int(stats.get("fauna_total", 0))
	build_ms[sid] = Time.get_ticks_msec() - t0
	if defer:
		print("[stations] %s built in %d ms" % [sid, build_ms[sid]])
	station_built.emit(sid, look)


## the builder's shared assets from the first look of its kind (its flora, dressed; its materials and texture cache), so it builds
## them once: its _ensure_shared_assets skips them once _flora_ready is set. (The two builders each dress their own: the second's
## dress_materials clears and refills the prototypes' table it is given.)
func _share_assets(src: Node3D, dst: Node3D) -> void:
	for k: String in ["_flora_protos", "_flora_by_species", "_flora_mats", "_pbr_mats", "_tex_cache"]:
		dst.set(k, src.get(k))
	dst.set("_flora_ready", true)


## the stations' living things step on the camera (the look's _process takes the camera it was given; at place time the open
## world's camera may not be in yet)
func _process(_dt: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	for look_v: Variant in looks.values():
		var look := look_v as Node3D
		if look.get("_active_cam") != cam:
			look.set("_active_cam", cam)


## the stations' elements a test seats: [station, node name, local position (look frame), the look] for every set piece, cargo
## stage and hero rig the builder put on its root
func elements() -> Array:
	var out: Array = []
	for sid: String in looks.keys():
		var look: Node3D = looks[sid]
		for root_nm: String in ["TwinsTwoHornsGuidePathsPass", "CatchOasesAndCaravansPass"]:
			var root := look.get_node_or_null(root_nm) as Node3D
			if root == null:
				continue
			for ch: Node in root.get_children():
				var n3 := ch as Node3D
				if n3 == null:
					continue
				var nm := str(n3.name)
				if nm.begins_with("Setpiece_") or nm.begins_with("TradeCargoStage") or n3 is KratorHeroStationRig:
					out.append([sid, nm, n3.position, look])
	return out
