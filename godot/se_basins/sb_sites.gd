extends Node3D
## THE SE STATIONS IN THE OPEN WORLD (godot/CLAUDE.md rule 8; the pattern of xanadu/xa_twins_sites.gd). Each of the biome
## testbed's 23 SE stations (Loom Chasms, Siphon Pits and the Slabfields: tectonic_basin/tb_region_look.gd; Ricochet Peaks:
## ricochetpeaks/rp_region_look.gd) is built by the station's OWN builder, called in place on the region's drawn ground: a
## look node per station at its pin (openworld/se-basins/stations.json, carried into the bake's index as drawn points), the
## builder given a sampler on the open world's ground (RegionSampler) and an empty page root, so everything it lays (the Yuni
## homesteads, cableways, cargo, the alien and Yuni flora, the craters' tors, pools, chimneys and veins, the fauna) stands on
## the drawn ground. No stand-in is written for any of them.
##
## The look sits at the pin less the page box's centre, lifted by dy: the drawn ground less the page's own, averaged on a ring
## round the box's centre (both builders keep a few absolute-height rules, Ring Lake's level 3,250 m and High Bowl's permafrost
## at 5,106 m: dy carries them to the drawn ground). Each builder's heavy shared assets (flora prototypes, PBR sets, kit packs)
## are built by the first look of its kind and lent to the rest (_share_assets). Ricochet's builder frees its kit packs when its
## look is deleted: the borrowers' copies are dropped at exit so each pack is freed once.

const TbRegionLook := preload("res://tectonic_basin/tb_region_look.gd")
const RpRegionLook := preload("res://ricochetpeaks/rp_region_look.gd")
const GcRegionLook := preload("res://greatchasm/gc_region_look.gd")
const RpFauna := preload("res://ricochetpeaks/rp_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const SiteGate := preload("res://xanadu/xa_site_gate.gd")
const SbFog := preload("res://se_basins/sb_inversion_fog.gd")
const KBuildCache := preload("res://krator/kbuild_cache.gd")
const TESTBED := "res://data/biome-testbed/"
const KITS := ["loom-chasms", "siphon-pits", "slabfields", "ricochetpeaks", "greatchasm"]
const STATIONS := {
	"loom-chasms": ["loom", "cradle", "monocline", "caelum", "whiteloom", "spindle-fan"],
	"siphon-pits": ["pitfloor", "terraces", "scarp", "arete", "polynya", "gjar-siphon-hinge"],
	"slabfields": ["foot", "leaner", "halves", "siphon-breach", "warp-head", "relay-corridor"],
	"ricochetpeaks": ["ringlake", "notch", "vents", "glasssheet", "highbowl"],
	# the Great Chasm's sill (px 1697,1028) lies inside the Loom Chasms' box: its station is the Sill trade post (the Yuni half, the Coyote
	# half, the qanat cistern, the boundary stones), built by the Great Chasm's own builder in place (the owner, 2026-12-23)
	"greatchasm": ["sill"],
}
## stations the SE bake's index does not carry: their drawn point is a settlement's in places.json (openworld/se-basins/tools/places.py)
const EXTRA_PINS := {"sill": "the-sill"}
const PLACES := "res://se_basins/places.json"
const WANT := ["stations", "flora", "fauna", "buildings", "cargo", "landforms"]
const SEAT_TOL := 2.5                  # metres: a piece this near the drawn ground is seated (tests/se_basins_open_test.gd)
## stations whose page ground is laid into the drawn ground before their builder runs (_lay_ground): the Loom's slot canyon
## (a 120 m floor 180 m under its mesa, benches at 90 m) that its cable spans and stryders hang in. -> [cell, ease] metres
const LAY_GROUND := {"loom": [8.0, 80.0]}
## THE LANDFORMS (sb_landforms.gd; the owner's references, 2026-12-22): each station's landform at the open world's scale,
## cut and filled round its centre before its builder runs. Frame: u along `deg`, v across it, metres from the box's centre.
## slab: at [u0, the raised edge's v], dir (+1: the scarp faces +v), len, back, lift, face, moat, moat_w, talus, mesa.
## maar: at [u, v], floor, rim (radii), rim_h, depth, gullies, gully, steps, breach [deg, half-width], cone [u, v, r, h]
const LANDFORMS := {
	"pitfloor": {"name": "the pit: a maar with a cinder cone on its floor", "deg": 20.0, "parts": [
		{"kind": "maar", "at": [0.0, 0.0], "floor": 420.0, "rim": 600.0, "rim_h": 40.0, "depth": 150.0, "gullies": 30, "gully": 14.0,
			"cone": [-250.0, 180.0, 110.0, 45.0], "seed": 3.0}]},
	"terraces": {"name": "travertine benches down a pit's east side", "deg": 0.0, "parts": [
		{"kind": "maar", "at": [-480.0, 0.0], "floor": 170.0, "rim": 780.0, "rim_h": 30.0, "depth": 120.0, "steps": 6, "gullies": 18,
			"gully": 3.0, "seed": 5.0}]},
	"scarp": {"name": "a fault step: a fluted mesa wall over the tollhouse", "deg": -15.0, "parts": [
		{"kind": "slab", "at": [0.0, 300.0], "dir": -1.0, "len": 3200.0, "back": 1400.0, "lift": 220.0, "face": 40.0, "talus": 0.15,
			"mesa": true, "seed": 7.0}]},
	"polynya": {"name": "a crater lake's maar", "deg": 0.0, "parts": [
		{"kind": "maar", "at": [0.0, 0.0], "floor": 380.0, "rim": 560.0, "rim_h": 35.0, "depth": 60.0, "gullies": 22, "gully": 9.0,
			"seed": 11.0}]},
	"gjar-siphon-hinge": {"name": "twin maars on the hinge", "deg": 10.0, "parts": [
		{"kind": "maar", "at": [-270.0, 0.0], "floor": 160.0, "rim": 260.0, "rim_h": 25.0, "depth": 70.0, "gullies": 18, "seed": 13.0},
		{"kind": "maar", "at": [300.0, 80.0], "floor": 140.0, "rim": 230.0, "rim_h": 22.0, "depth": 60.0, "gullies": 16, "seed": 17.0}]},
	"foot": {"name": "the foot of a tilted block's scarp", "deg": 30.0, "parts": [
		{"kind": "slab", "at": [0.0, 340.0], "dir": -1.0, "len": 3000.0, "back": 1100.0, "lift": 260.0, "face": 35.0, "moat": 25.0,
			"moat_w": 120.0, "talus": 0.14, "seed": 19.0}]},
	"leaner": {"name": "the back of a tilted block, its scarp beyond", "deg": -40.0, "parts": [
		{"kind": "slab", "at": [0.0, 700.0], "dir": 1.0, "len": 2800.0, "back": 1500.0, "lift": 280.0, "face": 35.0, "moat": 30.0,
			"moat_w": 150.0, "seed": 23.0}]},
	"halves": {"name": "one block split and slid apart (Hi'iaka)", "deg": 70.0, "parts": [
		{"kind": "slab", "at": [-450.0, -330.0], "dir": 1.0, "len": 2400.0, "back": 1000.0, "lift": 230.0, "face": 35.0, "moat": 20.0,
			"moat_w": 100.0, "seed": 29.0},
		{"kind": "slab", "at": [450.0, 330.0], "dir": -1.0, "len": 2200.0, "back": 900.0, "lift": 200.0, "face": 35.0, "moat": 20.0,
			"moat_w": 100.0, "seed": 31.0}]},
	"siphon-breach": {"name": "a maar breached through its wall", "deg": 0.0, "parts": [
		{"kind": "maar", "at": [0.0, 0.0], "floor": 300.0, "rim": 470.0, "rim_h": 35.0, "depth": 110.0, "gullies": 26, "gully": 12.0,
			"breach": [0.0, 22.0], "seed": 37.0}]},
	"warp-head": {"name": "an amphitheatre open to the south", "deg": 0.0, "parts": [
		{"kind": "maar", "at": [0.0, -150.0], "floor": 260.0, "rim": 520.0, "rim_h": 20.0, "depth": 160.0, "gullies": 34, "gully": 18.0,
			"breach": [90.0, 55.0], "seed": 41.0}]},
	"relay-corridor": {"name": "a relay ramp between two offset blocks", "deg": -25.0, "parts": [
		{"kind": "slab", "at": [-700.0, -420.0], "dir": 1.0, "len": 2600.0, "back": 1000.0, "lift": 200.0, "face": 35.0, "seed": 43.0},
		{"kind": "slab", "at": [700.0, 420.0], "dir": -1.0, "len": 2600.0, "back": 1000.0, "lift": 220.0, "face": 35.0, "seed": 47.0}]},
}
const SbLandforms := preload("res://se_basins/sb_landforms.gd")
const DY_RING := [120.0, 220.0]        # the ring dy is measured on, metres from the box's centre
const TB_SHARED := ["_flora_protos", "_flora_mats", "_pbr_mats", "_tex_cache"]
const RP_SHARED := ["_tex_cache", "_tex_sets", "_mats", "_kit_mat_cache", "_yuni_kit", "_postapoc_kit", "_tents_kit", "_flora_protos",
	"_detail_meshes", "_emerald_pool_mat"]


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


signal station_built(sid: String, look: Node3D)

var region: RefCounted = null
var defer := false                     # build distant stations lazily via SiteGate when eye comes within BUILD
var _first := {}                       # builder ("tb", "rp", "gc") -> first built look for asset sharing
var looks := {}                        # station -> its look
var frames := {}                       # station -> {kit, origin (scene), drawn_point (scene), box (Vector4, page frame), dy, px}
var records: Array = []                # [G data] {station, kit, at (scene), dy, px, stats}
var placed := {}                       # WANT kind -> count
var census := {}                       # [G data] camp id -> {people, housed, dwellings_added}: station-drawn camps housed by their census (krator/station_camps.gd)
var missing: Array = []                # stations with no pin or no station data
var notes: Array = []
var _borrowers: Array = []             # rp looks holding the first look's kit packs
var laid := {}                        # station -> its page ground laid by _lay_ground: {cell, ease, nodes, deepest_cut}
var decks: Array = []                 # the refitted inversion decks the day drives (_fit_deck, _tick_fog)
var fog_now := {}                     # the maars' fog this hour (sb_inversion_fog.gd): {fog, pool, D, hour}
var _fog: RefCounted = SbFog.new()
var _fog_t := -1.0
var pits: Array = []                  # the landforms' maars, scene frame: [station, Vector4(x, z, floor r, rim r)] (the ground shader, the pits' sward)
var _page_smp := {}                    # station -> its page's own ground (biome_testbed_sampler on world.json), for the re-seat


func report() -> Dictionary:
	return {"want": WANT, "placed": placed, "missing": missing, "records": records, "notes": notes, "laid": laid}


static func station_meta(kit: String, sid: String) -> Dictionary:
	var p := TESTBED + kit + "/" + sid + "/station_meta.json"
	if not FileAccess.file_exists(p):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if d is Dictionary else {}


static func all_stations() -> Array:
	var out: Array = []
	for kit: String in KITS:
		for sid: String in (STATIONS[kit] as Array):
			out.append([kit, sid])
	return out


## every station's frame in the scene: its drawn point, its page box, its look's origin and lift. [G data]
func frames_for(p_region: RefCounted) -> Dictionary:
	var cache_p := ""
	if KBuildCache.enabled():
		var meta: Variant = p_region.get("meta")
		var ck := KBuildCache.scoped_key([str(p_region.get("dir")), str(meta), KBuildCache.file_hash(PLACES)], ["res://se_basins/sb_sites.gd"])
		cache_p = KBuildCache.root().path_join("se_basins_frames-%s.bin" % ck)
		if FileAccess.file_exists(cache_p):
			var fr := FileAccess.open_compressed(cache_p, FileAccess.READ, FileAccess.COMPRESSION_ZSTD)
			if fr != null:
				var cached: Variant = fr.get_var()
				fr.close()
				if cached is Dictionary and (cached as Dictionary).get("frames") is Dictionary:
					for n_s: Variant in (cached as Dictionary).get("notes", []):
						notes.append(str(n_s))
					return ((cached as Dictionary)["frames"] as Dictionary).duplicate(true)
	var notes_before := notes.size()
	var out := {}
	for ks: Array in all_stations():
		var kit: String = ks[0]
		var sid: String = ks[1]
		var dp: Vector2 = p_region.call("station_point", sid)
		if dp.x == INF and EXTRA_PINS.has(sid) and FileAccess.file_exists(PLACES):
			var pl: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PLACES))
			var rec: Dictionary = (pl.get("settlements", {}) as Dictionary).get(EXTRA_PINS[sid], {})
			if rec.has("drawn"):
				dp = p_region.call("sphere_to_scene", float(rec.drawn[0]), float(rec.drawn[1]))
		var meta := station_meta(kit, sid)
		if dp.x == INF or meta.is_empty():
			continue
		var b: Array = meta.get("box", [-320.0, -320.0, 320.0, 320.0])
		var bx := Vector4(float(b[0]), float(b[1]), float(b[2]), float(b[3]))
		var bc := Vector2(0.5 * (bx.x + bx.z), 0.5 * (bx.y + bx.w))
		var o := dp - bc
		var st: Dictionary = ((p_region.call("se") as Dictionary).get("stations", {}) as Dictionary).get(sid, {})
		out[sid] = {"kit": kit, "origin": o, "drawn_point": dp, "box": bx, "dy": _dy_for(p_region, kit, sid, bx, o),
			"px": st.get("px", [])}
	if cache_p != "":
		DirAccess.make_dir_recursive_absolute(KBuildCache.root())
		var tmp := "%s.tmp-%d" % [cache_p, OS.get_process_id()]
		var fw := FileAccess.open_compressed(tmp, FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD)
		if fw != null:
			fw.store_var({"frames": out, "notes": notes.slice(notes_before)})
			fw.close()
			DirAccess.remove_absolute(cache_p)
			DirAccess.rename_absolute(tmp, cache_p)
	return out


func _ensure_page_smp(kit: String, sid: String, bx: Vector4) -> RefCounted:
	if _page_smp.has(sid):
		return _page_smp[sid]
	var wj := TESTBED + kit + "/" + sid + "/world.json"
	if not FileAccess.file_exists(wj):
		return null
	var smp: RefCounted = load("res://krator/biome_testbed_sampler.gd").new()
	smp.call("setup", {"id": kit}, {"id": sid, "box": [bx.x, bx.y, bx.z, bx.w]}, null, wj,
		TESTBED + kit + "/" + sid + "/far_terrain.json")
	_page_smp[sid] = smp
	return smp


## dy: the drawn ground less the page's own, on a ring round the box's centre (0 where the page has no ground)
func _dy_for(p_region: RefCounted, kit: String, sid: String, bx: Vector4, o: Vector2) -> float:
	var smp := _ensure_page_smp(kit, sid, bx)
	if smp == null:
		notes.append("%s: no page ground (world.json); dy 0" % sid)
		return 0.0
	var bc := Vector2(0.5 * (bx.x + bx.z), 0.5 * (bx.y + bx.w))
	var acc := 0.0
	var n := 0
	for i: int in 32:
		var a := TAU * float(i) / 32.0
		for rr: float in DY_RING:
			var q := bc + Vector2(cos(a), sin(a)) * rr
			var hp := float(smp.call("terrain_h", q.x, q.y))
			if not is_finite(hp) or absf(hp) > 20000.0:
				continue
			acc += float(p_region.call("height_at", q.x + o.x, q.y + o.y)) - hp
			n += 1
	if n == 0:
		notes.append("%s: its page ground reads nothing on the ring; dy 0" % sid)
		return 0.0
	return acc / float(n)


## the builders, on the finished ground. only: station ids to build (empty: all). cam, hazard_world: the scene's
func place(p_region: RefCounted, only: Array = [], cam: Camera3D = null, hazard_world: Variant = null) -> void:
	region = p_region
	if frames.is_empty():
		frames = frames_for(region)
	for k: String in WANT:
		placed[k] = 0
	for ks: Array in all_stations():
		var kit: String = ks[0]
		var sid: String = ks[1]
		if not only.is_empty() and not only.has(sid):
			continue
		if not frames.has(sid):
			missing.append(sid)
			continue
		var F: Dictionary = frames[sid]
		var o: Vector2 = F["origin"]
		var dy: float = F["dy"]
		var is_gc := kit == "greatchasm"
		var is_rp := kit == "ricochetpeaks" or is_gc          # the Great Chasm's builder takes Ricochet's call and stats
		var bk := "gc" if is_gc else ("rp" if is_rp else "tb")
		var look: Node3D = (GcRegionLook if is_gc else (RpRegionLook if is_rp else TbRegionLook)).new()
		look.name = "%s_%s" % [kit.replace("-", "_"), sid.replace("-", "_")]
		look.position = Vector3(o.x, dy, o.y)
		add_child(look)
		var smp := RegionSampler.new()
		smp.region = region
		smp.off = o
		smp.dy = dy
		smp.biome_id = kit
		smp.station_id = sid
		smp.core_box = F["box"]
		if LAY_GROUND.has(sid):
			_lay_ground(sid, o, dy, F["box"])
		elif LANDFORMS.has(sid) and region.has_method("add_shape"):
			var bx4: Vector4 = F["box"]
			var lf := SbLandforms.plan(region, sid, o + Vector2(0.5 * (bx4.x + bx4.z), 0.5 * (bx4.y + bx4.w)), LANDFORMS[sid])
			region.call("add_shape", lf["shape"])
			laid[sid] = lf["summary"]
			var lc: Vector2 = o + Vector2(0.5 * (bx4.x + bx4.z), 0.5 * (bx4.y + bx4.w))
			var lr := deg_to_rad(float(LANDFORMS[sid].get("deg", 0.0)))
			for P_v: Variant in (LANDFORMS[sid]["parts"] as Array):
				var P: Dictionary = P_v
				if P["kind"] == "maar":
					var pc: Vector2 = lc + Vector2(cos(lr), sin(lr)) * float(P["at"][0]) + Vector2(-sin(lr), cos(lr)) * float(P["at"][1])
					pits.append([sid, Vector4(pc.x, pc.y, float(P["floor"]), float(P["rim"]))])
			notes.append("%s: %s (lift %.0f m, cut %.0f m)" % [sid, LANDFORMS[sid]["name"], float(lf["summary"]["highest_lift"]),
				float(lf["summary"]["deepest_cut"])])
		looks[sid] = look
		var dp: Vector2 = F["drawn_point"]
		var rec := {"station": sid, "kit": kit, "at": [dp.x, float(region.call("height_at", dp.x, dp.y)), dp.y], "dy": dy,
			"px": F["px"], "ms": 0, "stats": {}}
		records.append(rec)
		placed["stations"] += 1
		if defer:
			SiteGate.register_deferred(look, smp.core_box, _build_station.bind(sid, kit, bk, is_rp, look, smp, F, rec, cam, hazard_world))
		else:
			SiteGate.register(look, smp.core_box)
			_build_station(sid, kit, bk, is_rp, look, smp, F, rec, cam, hazard_world)
	set_process(true)


func _build_station(sid: String, kit: String, bk: String, is_rp: bool, look: Node3D, smp: RegionSampler, F: Dictionary, rec: Dictionary, cam: Camera3D, hazard_world: Variant) -> void:
	if _first.has(bk) and _first[bk] != look and is_instance_valid(_first[bk]):
		_share_assets(bk, _first[bk], look)
	var o: Vector2 = F["origin"]
	var dy: float = F["dy"]
	var empty := Node3D.new()
	empty.name = "EmptyPage"
	look.add_child(empty)
	var t0 := Time.get_ticks_msec()
	var stats: Dictionary
	if is_rp:
		stats = look.call("apply_station", kit, sid, empty, smp, cam, hazard_world)
	else:
		stats = look.call("apply_station", kit, sid, empty, smp)
	empty.queue_free()
	stats["rigs_framed"] = _frame_rigs(sid, look)
	stats["reseated"] = _reseat(sid, look, o, dy)
	if laid.has(sid) and LANDFORMS.has(sid):
		_fit_deck(sid, look, o, F["box"])
	else:
		_clip_deck(sid, look, F["box"])
	placed["reseated"] = int(placed.get("reseated", 0)) + int(stats["reseated"])
	if not _first.has(bk) or not is_instance_valid(_first[bk]):
		_first[bk] = look
	rec["ms"] = Time.get_ticks_msec() - t0
	rec["stats"] = stats
	census.merge(stats.get("census", {}) as Dictionary, true)
	if is_rp:
		placed["flora"] += int(stats.get("total_flora", 0))
		placed["fauna"] += int(stats.get("fauna_total", 0))
		placed["buildings"] += int(stats.get("buildings_placed", 0))
		placed["cargo"] += int(stats.get("trade_cargo_placed", 0))
		placed["landforms"] += int(stats.get("cistern_built", 0)) + int(stats.get("qanat_shafts", 0)) + int(stats.get("boundary_stones", 0)) + \
			int(stats.get("dike_fins", 0)) + int(stats.get("shatter_tors", 0)) + int(stats.get("fumarole_pools", 0)) + \
			int(stats.get("erebus_chimneys", 0)) + int(stats.get("feni_veins", 0))
	else:
		placed["flora"] += int(stats.get("alien_flora", 0)) + int(stats.get("yuni_flora", 0))
		placed["fauna"] += _sum_counts(stats.get("fauna", {}))
		placed["buildings"] += int(stats.get("homestead_pieces", 0)) + int(stats.get("hydrated_sites", 0))
		placed["landforms"] += int(stats.get("cables_built", 0))
	station_built.emit(sid, look)


static func _sum_counts(d: Variant) -> int:
	var n := 0
	if d is Dictionary:
		for v: Variant in (d as Dictionary).values():
			n += int(v) if (v is int or v is float) else 0
	return n


## the builder's shared assets from the first look of its kind, so each builds them once (both skip their asset pass once
## _assets_ready is set). Ricochet's fauna is the look's own (its clear_pass clears it): each borrower makes its own
func _share_assets(bk: String, src: Node3D, dst: Node3D) -> void:
	for k: String in (RP_SHARED if bk == "rp" else TB_SHARED):
		dst.set(k, src.get(k))
	dst.set("_assets_ready", true)
	if bk == "rp":
		var fa: RefCounted = RpFauna.new()
		fa.call("ensure_materials", KitPbrHydrator.repo_root(), Callable(dst, "_tex"))
		dst.set("_fauna", fa)
		_borrowers.append(dst)


func _exit_tree() -> void:
	for b_v: Variant in _borrowers:
		var b := b_v as Node3D
		if b != null and is_instance_valid(b):
			for k: String in ["_yuni_kit", "_postapoc_kit", "_tents_kit"]:
				b.set(k, {})
	_borrowers.clear()


## the stations' living things step on the camera the scene shows
func _process(_dt: float) -> void:
	tick_fog()
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	for look_v: Variant in looks.values():
		var look := look_v as Node3D
		if look.get("_active_cam") != null and look.get("_active_cam") != cam:
			look.set("_active_cam", cam)


## THE MAARS' FOG BY THE HOUR (sb_inversion_fog.gd): the scene's sky (its model, site, hour, day, cloud cover) gives the pool's
## fog and depth; each deck's lid rides from just over its floor (a shallow pool) to its fitted lid (the pool to the brim:
## a maar's 55% of its wall, a slab's 30% of its lift), its cloud sea's opacity and its fog volume's density follow the fog,
## and the sea is hidden while there is none. Re-run when the clock moves 0.02 h (72 s of game time) or force is set
func tick_fog(force := false) -> void:
	if decks.is_empty():
		return
	var sky: Object = null
	var host := get_parent()
	while host != null and sky == null:
		var v: Variant = host.get("sky") if "sky" in host else null
		sky = v as Object if v is Object else null
		host = host.get_parent()
	if sky == null or sky.get("model") == null:
		return
	var t := float(sky.get("day")) * 24.0 + float(sky.get("hour"))
	if not force and absf(t - _fog_t) < 0.02:
		return
	_fog_t = t
	var model: Object = sky.get("model")
	var spx: Vector2 = sky.get("site_px")
	var pre: Dictionary = sky.get("preset")
	var cover := float(sky.get("cover"))
	if cover < 0.0:
		cover = float((pre.get("clouds", {}) as Dictionary).get("cover", 0.0))
	fog_now = _fog.call("state", model, model.call("site_at", spx.x, spx.y), float(sky.get("hour")), float(sky.get("day")), cover)
	fog_now["hour"] = float(sky.get("hour"))
	fog_now["cover"] = cover
	var f := float(fog_now["fog"])
	var pool := float(fog_now["pool"])
	# the decks meet the region's sky (PLAN issue 7): the builder's look reads `sky` from its parent, which the open world does
	# not set, so the cloud sea kept its defaults (full daylight, a fixed sun) and glowed at night. Daylight from the sun's
	# altitude (civil twilight to 6 degrees up), the sun's direction from the region's light
	var alt := float((model.call("sky_state", model.call("site_at", spx.x, spx.y), float(sky.get("hour")), float(sky.get("day"))) as Dictionary).get("sunAlt", 30.0))
	var daylight := smoothstep(-6.0, 6.0, alt)
	var sun_dir := Vector3(0.42, 0.68, 0.60).normalized()
	var sun_n := sky.get("sun") as DirectionalLight3D if sky.get("sun") is DirectionalLight3D else null
	if sun_n != null:
		sun_dir = sun_n.global_transform.basis.z.normalized()
		if sun_dir.y < -0.05:
			sun_dir = -sun_dir
	fog_now["daylight"] = daylight
	for d: Dictionary in decks:
		var deck := d["deck"] as Node3D
		if deck == null or not is_instance_valid(deck):
			continue
		var look := d["look"] as Node3D
		var cm := d["cm"] as ShaderMaterial
		var fm := d["fm"] as ShaderMaterial
		var sea := d["sea"] as Node3D
		if cm != null:
			cm.set_shader_parameter("u_daylight", daylight)
			cm.set_shader_parameter("u_sun_dir", sun_dir)
		if fm != null:
			fm.set_shader_parameter("u_daylight", daylight)
		if d.get("fixed", false):
			if fm != null:
				fm.set_shader_parameter("u_density", float(d["dens0"]) * f)
			if cm != null:
				cm.set_shader_parameter("u_opacity", float(d["op0"]) * f)
			if sea != null:
				sea.visible = f > 0.02
			d["op"] = float(d["op0"]) * f
			continue
		var depth := float(d["depth"])
		var lid := float(d["floor"]) + depth * lerpf(0.12 if d["maar"] else 0.05, 0.55 if d["maar"] else 0.3, pool)
		deck.position.y = float(d["y_fit"]) + (lid - float(d["lid_fit"]))
		var to_world := look.global_position.y - look.position.y
		if fm != null:
			fm.set_shader_parameter("u_lid_y", lid + to_world)
			fm.set_shader_parameter("u_floor_y", float(d["floor"]) + to_world)
			fm.set_shader_parameter("u_density", float(d["dens0"]) * f)
		if cm != null:
			cm.set_shader_parameter("u_opacity", float(d["op0"]) * f)
		if sea != null:
			sea.visible = f > 0.02
		d["lid"] = lid
		d["op"] = float(d["op0"]) * f


## the stations' boxes in the scene frame (the open world's plants and rocks keep out of them): Rect2 each, grown by pad
func keep_rects(pad: float = 12.0) -> Array:
	var out: Array = []
	for sid: String in frames.keys():
		var F: Dictionary = frames[sid]
		var b: Vector4 = F["box"]
		var o: Vector2 = F["origin"]
		out.append(Rect2(o.x + b.x - pad, o.y + b.y - pad, b.z - b.x + 2.0 * pad, b.w - b.y + 2.0 * pad))
	return out


## THE STATION'S OWN GROUND LAID INTO THE DRAWN GROUND (openworld/se-basins/PLAN.md, open issue 5; godot/CLAUDE.md rule 8:
## "dig basins with add_basin"). A round bowl cannot make a slot canyon with benches and sheer walls, so the page's whole
## ground goes in as a shape (xa_region_ground.gd add_shape, as Strongbow's bay): its box at `cell`, each node the page's height
## moved by the station's dy, weight 1 inside and eased to 0 over `ease` metres to the box's edge. Cut and fill: the canyon is
## cut, the mesa meets the drawn mesa (dy is their mean difference). Then the builder seats on it through the sampler
func _lay_ground(sid: String, o: Vector2, dy: float, bx: Vector4) -> void:
	var pg: RefCounted = _ensure_page_smp(str((frames.get(sid, {}) as Dictionary).get("kit", "")), sid, bx)
	if pg == null or not region.has_method("add_shape"):
		notes.append("%s: no page ground or no add_shape: its ground is not laid" % sid)
		return
	var cell: float = float(LAY_GROUND[sid][0])
	var ease_m: float = float(LAY_GROUND[sid][1])
	var nx := int(ceil((bx.z - bx.x) / cell)) + 1
	var nz := int(ceil((bx.w - bx.y) / cell)) + 1
	var H := PackedFloat32Array()
	var W := PackedFloat32Array()
	H.resize(nx * nz)
	W.resize(nx * nz)
	# the page's heights, and the plane of its mesa (the nodes within 25 m of its highest), least squares
	var HP := PackedFloat32Array()
	HP.resize(nx * nz)
	var hmax := -INF
	for j: int in nz:
		for i: int in nx:
			var hp := float(pg.call("terrain_h", bx.x + float(i) * cell, bx.y + float(j) * cell))
			HP[j * nx + i] = hp if is_finite(hp) and absf(hp) < 20000.0 else NAN
			if is_finite(HP[j * nx + i]):
				hmax = maxf(hmax, HP[j * nx + i])
	var A := Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO)
	var rhs := Vector3.ZERO
	for j: int in nz:
		for i: int in nx:
			var hp := HP[j * nx + i]
			if is_finite(hp) and hp > hmax - 25.0:
				var v := Vector3(1.0, float(i) * cell, float(j) * cell)
				A.x += v * v.x
				A.y += v * v.y
				A.z += v * v.z
				rhs += v * hp
	var pl := A.inverse() * rhs if absf(A.determinant()) > 1e-6 else Vector3(hmax, 0.0, 0.0)
	# CUT AS A DEPTH UNDER THE DRAWN GROUND (2026-12-21: the second shots and the test). Laid at the page's own heights the
	# canyon met the drawn ground only where the two agreed: filled, the mesa stood as a box; cut only, the Loom's west rim
	# was drawn ground 70 m under the canyon floor, so the slot had no west wall and its cables nothing to reach. Each node
	# now takes the drawn ground less the page's depth under its mesa's plane, so the slot, its benches and both walls are
	# cut into whatever the drawn ground does there
	# UNDER A PLANE OF THE DRAWN GROUND (2026-12-22, the test: the floor 52 m under the west rim, 198 under the east). The drawn
	# ground falls ~130 m across the slot's 160 m west bench, so depths under it node by node gave the slot a low west wall.
	# The depths now go under the drawn ground's own least-squares plane over the box: the page's relief whole, tilted as the
	# drawn ground runs, eased into it over the box's edge
	var HD := PackedFloat32Array()
	HD.resize(nx * nz)
	var Ad := Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO)
	var rd := Vector3.ZERO
	for j: int in nz:
		for i: int in nx:
			var hd0 := float(region.call("height_at", bx.x + float(i) * cell + o.x, bx.y + float(j) * cell + o.y))
			HD[j * nx + i] = hd0
			var vd := Vector3(1.0, float(i) * cell, float(j) * cell)
			Ad.x += vd * vd.x
			Ad.y += vd * vd.y
			Ad.z += vd * vd.z
			rd += vd * hd0
	var pd := Ad.inverse() * rd if absf(Ad.determinant()) > 1e-6 else Vector3(HD[0], 0.0, 0.0)
	var cut := 0.0
	for j: int in nz:
		var z := bx.y + float(j) * cell
		for i: int in nx:
			var x := bx.x + float(i) * cell
			var k := j * nx + i
			var hd := HD[k]
			if not is_finite(HP[k]):
				W[k] = 0.0
				H[k] = hd
				continue
			var depth := maxf(0.0, pl.x + pl.y * float(i) * cell + pl.z * float(j) * cell - HP[k])
			# level across the slot (x): a plane tilted 150 m across it still left the west rim 108 m over the floor; the drawn
			# ground's fall along x is taken up by the box's eased edge instead (test13, 2026-12-22)
			H[k] = pd.x + pd.y * float(nx - 1) * cell * 0.5 + pd.z * float(j) * cell - depth
			var edge := minf(minf(x - bx.x, bx.z - x), minf(z - bx.y, bx.w - z))
			W[k] = smoothstep(0.0, ease_m, edge)
			cut = maxf(cut, depth)
	region.call("add_shape", {"c": o, "ax": Vector2(1.0, 0.0), "az": Vector2(0.0, 1.0), "gx0": bx.x, "gz0": bx.y, "cell": cell,
		"nx": nx, "nz": nz, "H": H, "W": W, "id": "se." + sid + ".ground"})
	laid[sid] = {"cell": cell, "ease": ease_m, "nodes": nx * nz, "deepest_cut": cut}
	notes.append("%s: its page ground cut into the drawn ground's plane as depths under its mesa (%d x %d at %.0f m, the deepest cut %.0f m)" % [sid, nx, nz, cell, cut])


## THE CARAVAN RIGS PUT INTO THE STATION'S FRAME (2026-12-22, the hang check: 49 meshes 2.3-3.9 km over the ground). The Siphon
## Pits builder hitches its camel and wagon through KratorCaravanSpawner.pose_along_polyline, which sets the beast's and the
## trailer's GLOBAL transforms from a track given in the builder's local frame (krator/caravan_spawner.gd
## _set_node_world_or_local). On the station's own page that frame is the world; here the look sits at the frame origin and
## dy, so the rigs stood at the page's heights over the wrong ground. The shared spawner is left as it is: each rig the
## spawner holds is moved by its parent's transform once, so the track's local points become the frame's. Returns how many
func _frame_rigs(sid: String, look: Node3D) -> int:
	var n := 0
	var stack: Array[Node] = [look]
	while not stack.is_empty():
		var nd: Node = stack.pop_back()
		if nd.name == &"TectonicBasinCaravanAndLivestockSpawner" and nd is Node3D:
			var par := nd.get_parent() as Node3D
			if par == null:
				continue
			var P := par.global_transform
			for ch: Node in nd.get_children():
				var r3 := ch as Node3D
				if r3 == null or r3.has_meta("se_framed"):
					continue
				r3.global_transform = P * r3.global_transform
				r3.set_meta("se_framed", true)
				n += 1
			continue
		for ch: Node in nd.get_children():
			stack.append(ch)
	if n > 0:
		notes.append("%s: %d caravan rigs put into the station's frame (the spawner posed them in world space)" % [sid, n])
	return n


## THE PIECES THE PAGE'S GROUND PLACED, SEATED ON THE DRAWN GROUND (openworld/se-basins/PLAN.md, open issue 5). A builder
## seats most of what it lays through the sampler (the drawn ground), but some pieces stand at the page's own heights
## (a cable anchor at a fixed height, a terrace plinth, a glider's slot over the page's hill), and one dy for the whole
## station leaves them where the two grounds part (31 of 373 pieces off by more than 2.5 m). A piece that follows the
## page's ground better than the drawn ground is moved by the two grounds' difference under it, so it keeps its height over
## the ground (a glider stays aloft, an anchor goes back to the rock). Pieces the drawn ground placed are left alone.
## Returns how many moved
func _reseat(sid: String, look: Node3D, o: Vector2, dy: float) -> int:
	var f_rec: Dictionary = frames.get(sid, {})
	var pg: RefCounted = _ensure_page_smp(str(f_rec.get("kit", "")), sid, f_rec.get("box", Vector4.ZERO))
	if pg == null:
		return 0
	var moved := 0
	for root_nm: String in ["TectonicBasinCohesivePass", "RicochetPeaksRegionPassRoot", "GreatChasmRegionPassRoot"]:
		var root := look.get_node_or_null(root_nm) as Node3D
		if root == null:
			continue
		for ch: Node in root.get_children():
			var n3 := ch as Node3D
			if n3 == null or n3 is MultiMeshInstance3D or n3.position == Vector3.ZERO:
				continue
			var lp := look.to_local(n3.global_position)
			var hp := float(pg.call("terrain_h", lp.x, lp.z))
			if not is_finite(hp) or absf(hp) > 20000.0:
				continue
			var hd := float(region.call("height_at", lp.x + o.x, lp.z + o.y)) - dy
			var off_d := absf(lp.y - hd)
			if off_d <= SEAT_TOL or absf(lp.y - hp) + 0.5 >= off_d:
				continue
			n3.global_position.y += hd - hp
			moved += 1
	if moved > 0:
		notes.append("%s: %d pieces at the page's heights re-seated on the drawn ground" % [sid, moved])
	return moved


## THE INVERSION DECK ON THE LANDFORM (2026-12-22). The Siphon Pits' builder lays its cloud sea at the page's absolute lid
## (tb_region_look.gd SiphonInversionFogDeck: pitfloor 2,580 m, scarp 2,725 m, ...), a lid inside the page's pits. Over this
## station's own landform it hung over the plain (the batch-13 shots: white sheets over the aerials, its quads seen from under
## in the terraces maar). Refitted to the landform as the page meant it: a maar's lid at 55% of the way from its floor to the
## plain round it (the walls' upper part and the brim stand clear); a slab's at 30% of its lift over its foot. The fog volume's
## lid and floor (world heights in its shader) follow
func _fit_deck(sid: String, look: Node3D, o: Vector2, bx: Vector4) -> void:
	var deck := look.find_child("SiphonInversionFogDeck", true, false) as Node3D
	if deck == null:
		return
	var rec: Dictionary = LANDFORMS[sid]
	var P: Dictionary = (rec["parts"] as Array)[0]
	var a := deg_to_rad(float(rec.get("deg", 0.0)))
	var ax := Vector2(cos(a), sin(a))
	var az := Vector2(-sin(a), cos(a))
	var c := o + Vector2(0.5 * (bx.x + bx.z), 0.5 * (bx.y + bx.w))
	var pc: Vector2 = c + ax * float(P["at"][0]) + az * float(P["at"][1])
	var floor_y: float
	var lid: float
	if P["kind"] == "maar":
		floor_y = float(region.call("height_at", pc.x, pc.y))
		var ring: Array = []
		for k in 24:
			var th := TAU * float(k) / 24.0
			var q := pc + Vector2(cos(th), sin(th)) * float(P["rim"]) * 1.7
			ring.append(float(region.call("height_at", q.x, q.y)))
		ring.sort()
		var plain: float = ring[12]
		lid = floor_y + 0.55 * maxf(plain - floor_y, 0.0)
	else:
		var s_dir := float(P.get("dir", 1.0))
		var fq := pc + az * s_dir * (float(P["face"]) + 400.0)
		floor_y = float(region.call("height_at", fq.x, fq.y))
		lid = floor_y + 0.3 * float(P["lift"])
	# heights here are the region's; the look's own frame is the region's less dy (look.position.y); the world's, whatever the
	# parents add (the fog volume's shader reads world heights)
	var lid0 := float(deck.get_meta("lid_y", 0.0))
	var dy := look.position.y
	var shift := (lid - dy) - (look.to_local(deck.global_position).y + lid0)
	deck.position.y += shift
	var to_world := look.global_position.y - dy
	var fm := deck.get_meta("fog_vol_mat", null) as ShaderMaterial
	if fm != null:
		fm.set_shader_parameter("u_lid_y", lid + to_world)
		fm.set_shader_parameter("u_floor_y", floor_y + to_world)
	# the deck as the day has it: the maars' radiation fog (sb_inversion_fog.gd) sets its lid, opacity and fog density each
	# game minute or so (_tick_fog); the builder is unchanged
	var cm := deck.get_meta("cloud_mat", null) as ShaderMaterial
	var kmaar: bool = P["kind"] == "maar"
	var depth := (lid - floor_y) / (0.55 if kmaar else 0.3)
	decks.append({"station": sid, "deck": deck, "look": look, "floor": floor_y, "lid_fit": lid, "depth": depth, "maar": kmaar,
		"y_fit": deck.position.y, "cm": cm, "fm": fm, "op0": float(cm.get_shader_parameter("u_opacity")) if cm != null else 0.0,
		"dens0": float(fm.get_shader_parameter("u_density")) if fm != null else 0.0,
		"sea": deck.find_child("SiphonInversionCloudSea", false, false), "lid": lid, "op": 0.0})
	notes.append("%s: its inversion deck refitted to the landform (lid %.0f m, %.0f m over the floor; moved %+.0f m)" % [sid, lid,
		lid - floor_y, shift])
	_fit_sea(decks[decks.size() - 1])


## A STATION WITH A DECK AND NO LANDFORM (arete, ...): the builder's cloud sea spans 6.2 km at the page's lid, which lies in
## the page's own gullies inside its box; past the box the drawn ground falls away and the sheet hung 144 m in the air (the
## grey sheet over Terraces and Siphon Breach, PLAN issues 12 and 15; found by tests/sb_sky_probe.gd). Its sea is scaled
## down round its centre to the page's box (the builder's radial fade then lies inside the box), its lid kept; the day drives
## its opacity and fog as the landforms' decks (tick_fog), the lid fixed
func _clip_deck(sid: String, look: Node3D, bx: Vector4) -> void:
	var deck := look.find_child("SiphonInversionFogDeck", true, false) as Node3D
	if deck == null:
		return
	var sea := deck.find_child("SiphonInversionCloudSea", false, false) as MeshInstance3D
	if sea == null or sea.mesh == null:
		return
	var span := sea.mesh.get_aabb().size.x
	var k := minf(1.0, 0.95 * minf(bx.z - bx.x, bx.w - bx.y) / maxf(span, 1.0))
	sea.scale = Vector3(k, 1.0, k)
	var fv := deck.find_child("SiphonInversionFogVolume", false, false) as FogVolume
	if fv != null:
		var lim := 0.9 * minf(bx.z - bx.x, bx.w - bx.y)
		fv.size = Vector3(minf(fv.size.x, lim), fv.size.y, minf(fv.size.z, lim))
	var cm := deck.get_meta("cloud_mat", null) as ShaderMaterial
	var fm := deck.get_meta("fog_vol_mat", null) as ShaderMaterial
	var lid := float(deck.get_meta("lid_y", 0.0)) + look.to_local(deck.global_position).y + look.position.y
	decks.append({"station": sid, "deck": deck, "look": look, "fixed": true, "lid": lid, "op": 0.0, "cm": cm, "fm": fm, "sea": sea,
		"op0": float(cm.get_shader_parameter("u_opacity")) if cm != null else 0.0,
		"dens0": float(fm.get_shader_parameter("u_density")) if fm != null else 0.0})
	notes.append("%s: its inversion deck clipped to the page's box (x%.2f of %.0f m)" % [sid, k, span])
	_fit_sea(decks[decks.size() - 1])


## A DECK'S SEA HELD INSIDE THE GROUND THAT POOLS IT: a cold-air pool fills its hollow up to the lid and no further, so the
## sea's half-width is cut until the ground at 0.7 of it stands within 28 m of the lid all round (two of 16 bearings may
## fall away, a gully or an outlet). The lid tested is the deck's highest (the landforms' lid_fit, a full pool; the clipped
## decks' fixed lid), so every lower lid the day gives fits too. A deck with no hollow under it (a ridge's: arete's on the
## open world's ground) pools nothing: it is hidden and leaves the day's list
func _fit_sea(d: Dictionary) -> void:
	var sea := d["sea"] as MeshInstance3D
	if sea == null or sea.mesh == null:
		return
	var lid := float(d.get("lid_fit", d["lid"]))
	var half_w := 0.5 * sea.mesh.get_aabb().size.x
	var sc: Vector3 = region.call("local_to_scene", sea.global_position)
	var k0 := sea.scale.x
	var best_k := k0
	var best_bad := 99
	var k := k0
	while k > 0.015:
		var bad := 0
		for i in 16:
			var th := TAU * float(i) / 16.0
			var q := Vector2(sc.x, sc.z) + Vector2(cos(th), sin(th)) * half_w * k * 0.7
			var lk: Dictionary = region.call("lake_at", q.x, q.y)
			var g := maxf(float(region.call("height_at", q.x, q.y)), float(lk.get("level", -1e9)))
			if lid > g + 28.0:
				bad += 1
		if bad < best_bad:
			best_bad = bad
			best_k = k
		if bad <= 2:
			break
		k *= 0.9
	var deck := d["deck"] as Node3D
	if best_bad > 2:
		deck.visible = false
		decks.erase(d)
		notes.append("%s: its inversion deck pools nothing on the open world's ground (lid %.0f m over no hollow): hidden" % [
			str(d["station"]), lid])
		return
	sea.scale = Vector3(best_k, 1.0, best_k)
	var fv := deck.find_child("SiphonInversionFogVolume", false, false) as FogVolume
	if fv != null:
		var lim := 2.0 * half_w * best_k * 0.85
		fv.size = Vector3(minf(fv.size.x, lim), fv.size.y, minf(fv.size.z, lim))
	if best_k < k0:
		notes.append("%s: its sea cut to the hollow that pools it (x%.2f, %.0f m across)" % [str(d["station"]), best_k,
			2.0 * half_w * best_k])


## every element the builders put down a test seats: [station, node, the look] for each MeshInstance3D / MultiMeshInstance3D /
## Node3D directly under a builder's pass root
func elements() -> Array:
	var out: Array = []
	for sid: String in looks.keys():
		var look: Node3D = looks[sid]
		for root_nm: String in ["TectonicBasinCohesivePass", "RicochetPeaksRegionPassRoot", "GreatChasmRegionPassRoot"]:
			var root := look.get_node_or_null(root_nm) as Node3D
			if root == null:
				continue
			for ch: Node in root.get_children():
				if ch is Node3D:
					out.append([sid, ch, look])
	return out
