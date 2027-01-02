extends Node3D
## THE RIFT'S, THE RIFT RIM'S, THE LABYRINTH'S, THE COPPER GLACIER'S AND FIREBLISS'S STATIONS IN GREATER XANADU (2026-12-21;
## openworld/xanadu-sphere/PLAN-WEST-EXPANSION.md). The biome testbed's stations of the five biomes the west expansion took in
## are each built by the stations' OWN builder, called in place (godot/CLAUDE.md rule 8), as xanadu/xa_bowl_se_sites.gd runs
## the Bowl's: rift/rf_station_look.gd (floor, savannah, jungle, highland, plateau), riftrim/rr_station_look.gd (ten),
## labyrinth/lb_station_look.gd (gate, paddocks, mesas, pits) and mountain_volcano_glacier/mvg_region_look.gd (the Copper
## Glacier's four, Firebliss's five), on the drawn ground through a sampler that reads the open world's region.
## WHERE: each station at its pin (openworld/xanadu-sphere/west-expansion-pins.json, scale model 5.1 px), drawn by the
## expansion's bake (tools/bake_west_expansion.py: the drawn index's "west_expansion" pins, sphere frame). The look's origin is
## set so its page box's centre falls on the drawn point; its content stands at 1:1 round it.
## THE PAGE'S HEIGHTS. These builders read page heights (the Rift floor's sea at page 0, the north rim's lakes over 3,100 m,
## the Pit Tarn at 2,848.25 m), and the drawn ground stands elsewhere (height version c). Each look is therefore lifted by dy,
## the drawn ground under its page's hero view less the page's ground there (the view's eye height less its height over the
## ground: station_meta.json), and its sampler answers the drawn ground less dy: the builder works in its page's heights and
## what it builds lands on the drawn ground. The Pit Tarn is dug (region.add_basin) and its station's dy taken from it.
## WHAT IS LEFT OUT, and why: the pages' exported worlds (ground, water, the exported items: an empty page root is handed
## over, as the SE expansion's and the Twins' sites do), so whatever a page drew only in its export is not here (the Hall of
## Heroes and its stacks at the gate, the Mesas' pueblo, Firebliss's camps: the settlement sessions' pins); the Rift's `maze`
## station (an underground page: the tubes are the Twins' tubes mount's kind of work, not a surface station); the overlay
## passes the testbed adds on some of these stations (volcanic_lava/vl_lava_pass.gd and rheolith/rh_volcanic_pass.gd on
## Firebliss's mons, glass and glen, hearths_gills/hg_thermosynth_and_gills.gd on the rim's hearths and ledge): each wants its
## own hazard world and page ground, a pass of its own. No host sky: the builders read a parent's `sky`, and this node has none.
## Test: tests/xanadu_west_test.gd.

const SiteGate := preload("res://xanadu/xa_site_gate.gd")
const KRand := preload("res://tests/rand/krand.gd")
const Smp := preload("res://krator/biome_testbed_sampler.gd")
const TESTBED := "res://data/biome-testbed/"
const BUILDERS := {
	"rift": "res://rift/rf_station_look.gd",
	"riftrim": "res://riftrim/rr_station_look.gd",
	"labyrinth": "res://labyrinth/lb_station_look.gd",
	"copperglacier": "res://mountain_volcano_glacier/mvg_region_look.gd",
	"firebliss": "res://mountain_volcano_glacier/mvg_region_look.gd",
}
const KITS := {
	"rift": ["floor", "savannah", "jungle", "highland", "plateau"],
	"riftrim": ["ledge", "escarpment", "lakes", "hearths", "fowlers", "gorge", "pass", "barrens", "icecut", "ice"],
	"labyrinth": ["gate", "paddocks", "mesas", "pits"],
	"copperglacier": ["snout", "azurite", "icefield", "pass"],
	"firebliss": ["vale", "glen", "east", "mons", "glass"],
}
const NAMES := {"rift": "The Rift", "riftrim": "Rift rim", "labyrinth": "Labyrinth", "copperglacier": "Copper Glacier", "firebliss": "Firebliss"}
const WITH_KIT := ["copperglacier", "firebliss"]           # mvg_region_look.apply_station takes the biome first
const SHARED := ["_flora_protos", "_flora_by_species", "_flora_mats", "_tex_cache", "_fb_lplant_protos"]
## the Pit Tarn (labyrinth/lb_station_look.gd: a water sheet at page y 2,848.25 within 224 m of page -1700, -1050). Here it lies at
## the foot of a cliff, so its bank goes on as the pit's `wall` until it meets the ground; the lake the bake drew beside it, 24 m over
## the beck that feeds them both, gives way to it; and its water is the region's own laguna, seen from afar and known to the plants
## and the walker (the look's sheet, the same water once more, is hidden). --old-pit-tarn: as it was
const TARNS := {"labyrinth:pits": {"at": Vector2(-1700.0, -1050.0), "r": 224.0, "y": 2848.25, "depth": 2.25, "reach": 90.0, "wall": 200.0,
	"sheet": "PitTarnGroundedWater"}}


## the station's sampler on the open world's ground: station-local x, z (the look's frame) to the scene's by OFF, heights
## less DY (the module's docstring)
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
var looks := {}                        # "kit:station" -> its look
var frames := {}                       # "kit:station" -> {kit, sid, origin (scene), drawn_point (scene), box (page frame), px, dy}
var records: Array = []                # [G data] {station, kit, at (scene), px, dy, stats}
var placed := {"stations": 0}
var missing: Array = []
var notes: Array = []
var _first := {}                       # builder path -> its first look (the shared assets' owner)
var defer := false                     # xanadu_open defer_stations: each look's build waits for the eye (xa_site_gate.gd BUILD)
var build_ms := {}                     # "kit:station" -> its build's time


func report() -> Dictionary:
	return {"placed": placed, "missing": missing, "records": records, "notes": notes}


static func count() -> int:
	var n := 0
	for kit: String in KITS.keys():
		n += (KITS[kit] as Array).size()
	return n


static func _station_meta(kit: String, sid: String) -> Dictionary:
	var p := TESTBED + kit + "/" + sid + "/station_meta.json"
	if not FileAccess.file_exists(p):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if d is Dictionary else {}


## the expansion's pins as the bake drew them (sphere frame), from the drawn index. [G data]
static func pins_of(p_region: RefCounted) -> Dictionary:
	var idx: Dictionary = p_region.get("idx") if p_region.get("idx") is Dictionary else {}
	return ((idx.get("west_expansion", {}) as Dictionary).get("pins", {})) as Dictionary


## every station's frame in the scene: its drawn point, its page box, its look's origin, the page ground under its hero view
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
			var F := {"kit": kit, "sid": sid, "origin": sc - bc, "drawn_point": sc, "box": bx, "px": pin["px"]}
			var hv: Dictionary = meta.get("hero_view", {})
			if hv.has("pos") and hv.has("agl"):
				var hp: Array = hv["pos"]
				# the hero view's ground point, kept inside the station's box (a view from outside looks in at it)
				F["ref"] = Vector2(clampf(float(hp[0]), bx.x, bx.z), clampf(float(hp[2]), bx.y, bx.w))
				F["ref_page_h"] = float(hp[1]) - float(hv["agl"])
				F["ref_inside"] = float(hp[0]) >= bx.x and float(hp[0]) <= bx.z and float(hp[2]) >= bx.y and float(hp[2]) <= bx.w
			out[kit + ":" + sid] = F
	return out


## before the rivers: the frames, the looks' lifts, the Pit Tarn's basin, and the stations' boxes kept from the open world's
## lowland plants where a station builds its own water's edge
func lay_grounds(p_region: RefCounted) -> void:
	region = p_region
	frames = frames_for(region)
	for key: String in frames.keys():
		var F: Dictionary = frames[key]
		var o: Vector2 = F["origin"]
		var dp: Vector2 = F["drawn_point"]
		if TARNS.has(key):
			var T: Dictionary = TARNS[key]
			var c: Vector2 = (T["at"] as Vector2) + o
			var r: float = T["r"]
			var lo := INF
			for k: int in 48:
				var a := TAU * float(k) / 48.0
				var hq := float(region.call("height_at", c.x + cos(a) * r, c.y + sin(a) * r))
				if is_finite(hq):
					lo = minf(lo, hq)
			if is_finite(lo):
				var level := lo - 0.4
				var old := OS.get_cmdline_user_args().has("--old-pit-tarn")
				region.call("add_basin", c, r, level, float(T["depth"]), float(T["reach"]), 0.0 if old else float(T["wall"]))
				F["dy"] = level - float(T["y"])
				notes.append("%s: its tarn dug at %.1f m drawn (dy %.1f m)" % [key, level, float(F["dy"])])
				if not old:
					F["sheet"] = T["sheet"]
					# (within all that the dig takes, and two of the land's cells more for the lake's own bank: bake_natural_land.py dries it where
					# the pit's ground is held, and within the tarn's own shore alone what it left of it hung on at the edge of the dig)
					var gone := int(region.call("drop_lakes", c, r + float(T["wall"]) + 32.0, level))
					region.call("add_laguna", "gxw.tarn." + str(F["sid"]), level, [c.x - r, c.y - r, c.x + r, c.y + r])
					if gone > 0:
						notes.append("%s: the bake's lake over it gave way (%d rows)" % [key, gone])
				continue
		if F.has("ref") and bool(F.get("ref_inside", false)):
			var rp: Vector2 = F["ref"]
			var hg := float(region.call("height_at", rp.x + o.x, rp.y + o.y))
			F["dy"] = (hg - float(F["ref_page_h"])) if is_finite(hg) else 0.0
		else:
			# no view inside the box: the page ground is not known here, so the page's height at the view is laid on the box's centre
			var hc := float(region.call("height_at", dp.x, dp.y))
			F["dy"] = (hc - float(F.get("ref_page_h", 0.0))) if is_finite(hc) else 0.0
	var keeps: Variant = region.get("site_keeps")
	if keeps is Array:
		for key: String in frames.keys():
			var dp2: Vector2 = (frames[key] as Dictionary)["drawn_point"]
			(keeps as Array).append(Vector3(dp2.x, dp2.y, 90.0))
	if frames.size() < count():
		notes.append("%d of %d stations have a pin and station data (the expansion's bake merged? west_expansion.pins)" % [frames.size(), count()])


## the builders, on the finished ground. only: "kit:station" keys or bare station ids to build (empty: all)
func place(p_region: RefCounted, only: Array = []) -> void:
	region = p_region
	if frames.is_empty():
		lay_grounds(region)
	placed = {"stations": 0}
	for kit: String in KITS.keys():
		placed[kit] = 0
		for sid: String in (KITS[kit] as Array):
			var key := kit + ":" + sid
			if not only.is_empty() and not only.has(key) and not only.has(sid) and not only.has(kit):
				continue
			if not frames.has(key):
				missing.append(key)
				continue
			var F: Dictionary = frames[key]
			var o: Vector2 = F["origin"]
			var dp: Vector2 = F["drawn_point"]
			var hg := float(region.call("height_at", dp.x, dp.y))
			if not is_finite(hg):
				missing.append(key)
				notes.append("%s: no drawn ground at its pin" % key)
				continue
			var look: Node3D = (load(BUILDERS[kit]) as GDScript).new()
			look.name = "West_%s_%s" % [kit, sid]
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
			looks[key] = look
			var rec := {"station": sid, "kit": kit, "at": [dp.x, hg, dp.y], "px": F["px"], "dy": dy, "stats": {}}
			records.append(rec)
			placed["stations"] += 1
			placed[kit] += 1
			# Defer all distant stations via SiteGate when defer is enabled (the first station of each builder entering
			# within BUILD populates _first and emits station_built so Rift flora/glow lend lazily; headless has defer == false)
			if defer:
				SiteGate.register_deferred(look, smp.core_box, _build_look.bind(look, key, smp, rec))
			else:
				SiteGate.register(look, smp.core_box)
				_build_look(look, key, smp, rec)
	set_process(true)


signal station_built(key: String, look: Node3D)


## a station's own build (its builder's apply_station) on its placed look: in place, or when the gate first finds the eye near
## it (defer), as xa_bowl_se_sites.gd does
func _build_look(look: Node3D, key: String, smp: RegionSampler, rec: Dictionary) -> void:
	var t0 := Time.get_ticks_msec()
	var kit: String = rec["kit"]
	var sid: String = rec["station"]
	var path: String = BUILDERS[kit]
	if _first.has(path):
		_share_assets(_first[path], look)
	var empty := Node3D.new()
	empty.name = "EmptyPage"
	look.add_child(empty)
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if WITH_KIT.has(kit):
		rec["stats"] = look.call("apply_station", kit, sid, empty, smp, cam)
	else:
		rec["stats"] = look.call("apply_station", sid, empty, smp, cam)
	empty.queue_free()
	var F: Dictionary = frames.get(key, {})
	if F.has("sheet"):
		var sheet := look.find_child(String(F["sheet"]), true, false) as Node3D
		if sheet != null:
			sheet.visible = false
	feathered += _feather_edge(look, smp.core_box)
	if not _first.has(path):
		_first[path] = look
	build_ms[key] = Time.get_ticks_msec() - t0
	if defer:
		print("[stations] %s built in %d ms" % [key, build_ms[key]])
	station_built.emit(key, look)


## A STATION'S PLANTS THIN OUT AT ITS PAGE'S EDGE (the first shots, 2026-12-22: each ended on a straight line). The builders
## scatter to their page box's edge; on the open ground the outer EDGE_BAND of it loses instances, more toward the edge and
## all of them at the corners (the box's edge drawn as a rounded one, wavering). By the instance's place, so a tree's trunk and
## crown, two MultiMeshes at one point, go or stay together. Only scatters (EDGE_MIN instances and more reaching into the
## band); an instance dropped is scaled to nothing where it stood. Returns how many
const EDGE_BAND := 0.34               # of the box's half width
const EDGE_MIN := 24
var feathered := 0


static func edge_keep(box: Vector4, x: float, z: float) -> float:
	var hx := maxf((box.z - box.x) * 0.5, 1.0)
	var hz := maxf((box.w - box.y) * 0.5, 1.0)
	var qx := absf(x - (box.x + box.z) * 0.5) / hx
	var qz := absf(z - (box.y + box.w) * 0.5) / hz
	# a superellipse's radius: 1 on the middle of a side, past 1 toward a corner; its line wavers by a slow field
	var r := pow(pow(qx, 4.0) + pow(qz, 4.0), 0.25) + (Smp.vnoise2(x / 70.0, z / 70.0, 2213) - 0.5) * 0.22
	return 1.0 - smoothstep(1.0 - EDGE_BAND, 1.0, r)


func _feather_edge(look: Node3D, box: Vector4) -> int:
	var cut := 0
	for n: Node in look.find_children("*", "MultiMeshInstance3D", true, false):
		var mmi := n as MultiMeshInstance3D
		var mm := mmi.multimesh
		if mm == null or mm.instance_count < EDGE_MIN or mm.transform_format != MultiMesh.TRANSFORM_3D:
			continue
		var buf := mm.buffer
		var stride := 12 + (4 if mm.use_colors else 0) + (4 if mm.use_custom_data else 0)
		if buf.size() != mm.instance_count * stride:
			continue
		# the node's frame in the look's
		var xf := Transform3D.IDENTITY
		var p: Node = mmi
		while p != look and p is Node3D:
			xf = (p as Node3D).transform * xf
			p = p.get_parent()
		var hit := 0
		for i in mm.instance_count:
			var o := i * stride
			var q := xf * Vector3(buf[o + 3], buf[o + 7], buf[o + 11])
			var k := edge_keep(box, q.x, q.z)
			if k >= 1.0 or KRand.unit(KRand.cell(2217, int(round(q.x * 4.0)), int(round(q.z * 4.0)))) < k:
				continue
			for e: int in [0, 1, 2, 4, 5, 6, 8, 9, 10]:
				buf[o + e] = 0.0
			hit += 1
		if hit > 0:
			mm.buffer = buf
			mmi.set_meta("feathered", hit)
			cut += hit
	return cut


## the Rift's own flora as its station's builder made and dressed it: {protos, by_species}, for the open country between the
## stations (xanadu/xa_flora.gd lend_rift); {} where no Rift station was built
func rift_library() -> Dictionary:
	var look: Variant = _first.get(BUILDERS["rift"])
	if look == null or not ("_flora_protos" in look) or (look.get("_flora_protos") as Dictionary).is_empty():
		return {}
	return {"protos": look.get("_flora_protos"), "by_species": look.get("_flora_by_species"), "mats": look.get("_flora_mats")}


## the builder's shared assets from its first look (the flora prototypes, the texture cache), where the builder keeps them
func _share_assets(src: Node3D, dst: Node3D) -> void:
	var had := false
	for k: String in SHARED:
		if k in src and k in dst:
			dst.set(k, src.get(k))
			had = had or k == "_flora_protos"
	if had and "_flora_ready" in dst and bool(src.get("_flora_ready")):
		dst.set("_flora_ready", true)


## the stations' living things step on the camera (each look's _process reads the camera it was given)
func _process(_dt: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	for look_v: Variant in looks.values():
		var look := look_v as Node3D
		if "_active_cam" in look and look.get("_active_cam") != cam:
			look.set("_active_cam", cam)


## the page ground the look was built on, back in the scene: a look-frame point's drawn ground (y in the look's frame)
func ground_local(key: String, x: float, z: float) -> float:
	var F: Dictionary = frames[key]
	var o: Vector2 = F["origin"]
	return float(region.call("height_at", x + o.x, z + o.y)) - float(F.get("dy", 0.0))


## what each look built, for a test to seat: [key, node path, Node3D] for every Node3D with a mesh or a multimesh under it,
## two levels under the look (the builders' own roots and their children)
func elements() -> Array:
	var out: Array = []
	for key: String in looks.keys():
		var look: Node3D = looks[key]
		for r: Node in look.get_children():
			for ch: Node in r.get_children():
				if ch is Node3D:
					out.append([key, str(r.name) + "/" + str(ch.name), ch])
	return out
