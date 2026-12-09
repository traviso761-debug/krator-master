class_name XaGodsHearth
extends RefCounted
## GOD'S HEARTH IN THE XANADU SPHERE (2026-12-09; the owner: "gods hearth once we have xanadu rebaked"). The caldera's polygon
## on the map (regions.json "godshearth", baked by openworld/xanadu-sphere/tools/bake_biome_mask.py into a signed-distance mask
## in the sphere's drawn frame, 1:20) says where its own flora grows; its five stations (biomes/godshearth PLAN.md section 7:
## the North Wall's bench, the Grove, the Hot Lake, the terraces on its shore, the Spillway) are sited by
## xanadu/xa_godshearth_sites.gd, which runs each station's own builder (godot/godshearth/gh_station_look.gd) in place on the
## drawn ground (godot/CLAUDE.md rule 8). Between them the open world's placer (xa_flora.gd) grows the caldera's trees by the
## soil's heat, as the station pages do (gh_station_look.gd _populate_hearth_flora; BIOME_OPENWORLD_HANDOFF.md section 3A):
##   T >= 62 C      the boiling cores and sinter aprons: no tree, the brimstone lily at the pools' rims
##   26 .. 62 C     the climax hearth belt: the caldera hearth and the cathedral organ-hearth (more of them at the Grove)
##   10 .. 26 C     the ghost fringe: the bobby-sock ghost-hearth, a few caldera hearths
##   under 10 C     the cool rim: Xanadu's own montane trees (the placer's), the caldera cushion on the floor
## The soil's heat is the vents' (each hot pool the sites place registers itself: add_vent) over a fissure field that runs
## warm along the floor's cracks (the station's fiss_n). The border is a dithered ecotone BAND wide, as Opal Valley's.
## [G data] except build_protos and dress, which build meshes and bind textures.

const KRand := preload("res://tests/rand/krand.gd")
const Smp := preload("res://krator/biome_testbed_sampler.gd")
const GhHearthFlora := preload("res://godshearth/gh_hearth_flora.gd")

const MASK_PNG := "res://data/xanadu-sphere/biomes/godshearth.png"
const MASK_JSON := "res://data/xanadu-sphere/biomes/godshearth.json"
## north to south: the wall's bench, the Grove, the Hot Lake, its terraces, the Spillway (the "along" line)
const STATIONS := ["amberheadwall", "ventgrove", "prismbasin", "terraces", "xanaduspill"]
const BAND := 400.0                 # the border's half width, metres (the hand-off's 340 left a 0.33 step in one 60 m bin, against the 0.3 the test holds)
const JITTER := 150.0               # the noise moving the edge, metres
const OWN_SHARE := 0.86             # of the trees inside, the share the caldera's own take where the soil is warm (the rest Xanadu's)
const FLOOR_SHARE := 0.8            # of the floor's cells inside, the share the caldera's own floor takes
const T_BOIL := 62.0                # degrees C over which no tree stands
const T_BELT := 26.0                # the climax belt's cool edge
const T_FRINGE := 10.0              # the ghost fringe's cool edge
const VENT_SIGMA := 90.0            # metres: a vent's warmth falls off as a gaussian of this (plus its pool's radius)

static var band := BAND             # the test's negative sets both to 0: a hard edge
static var jitter := JITTER
static var _mask := {}              # {data, box, cell, nx, nz, scale, stations (sphere frame)}
static var vents: Array = []        # [{p: Vector2 (sphere frame), r, t}] the hot pools' records (xa_godshearth_sites.gd)


static func load_mask() -> bool:
	if not _mask.is_empty():
		return true
	if not FileAccess.file_exists(MASK_JSON):
		return false
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(MASK_JSON))
	var img := Image.load_from_file(ProjectSettings.globalize_path(MASK_PNG))
	if not (doc is Dictionary) or img == null:
		return false
	img.convert(Image.FORMAT_L8)
	var st := PackedVector2Array()
	for s: String in STATIONS:
		var dr: Array = ((doc["stations"] as Dictionary)[s] as Dictionary)["drawn"]
		st.append(Vector2(float(dr[0]), float(dr[1])))
	var bx: Array = doc["box"]
	_mask = {"data": img.get_data(), "box": Vector4(bx[0], bx[1], bx[2], bx[3]), "cell": float(doc["cell"]),
		"nx": int((doc["n"] as Array)[0]), "nz": int((doc["n"] as Array)[1]), "scale": float(doc["scale"]), "stations": st}
	return true


static func loaded() -> bool:
	return not _mask.is_empty()


## the stations' drawn points (sphere frame), in STATIONS' order
static func stations() -> PackedVector2Array:
	return _mask.get("stations", PackedVector2Array())


## the signed distance to the caldera's edge at a point of the sphere's frame, metres (negative inside)
static func d_at(sx: float, sz: float) -> float:
	if _mask.is_empty():
		return 1e9
	var b: Vector4 = _mask["box"]
	var c: float = _mask["cell"]
	var nx: int = _mask["nx"]
	var nz: int = _mask["nz"]
	var fx := (sx - b.x) / c - 0.5
	var fz := (sz - b.y) / c - 0.5
	if fx < 0.0 or fz < 0.0 or fx > float(nx - 1) or fz > float(nz - 1):
		var ox := maxf(maxf(b.x - sx, sx - b.z), 0.0)
		var oz := maxf(maxf(b.y - sz, sz - b.w), 0.0)
		return 2048.0 + Vector2(ox, oz).length()
	var i := int(fx)
	var j := int(fz)
	var tx := fx - float(i)
	var tz := fz - float(j)
	var i1 := mini(i + 1, nx - 1)
	var j1 := mini(j + 1, nz - 1)
	var D: PackedByteArray = _mask["data"]
	var a := lerpf(float(D[j * nx + i]), float(D[j * nx + i1]), tx)
	var bb := lerpf(float(D[j1 * nx + i]), float(D[j1 * nx + i1]), tx)
	return (lerpf(a, bb, tz) - 128.0) * float(_mask["scale"])


## the caldera's weight at a point: 1 inside, 0 outside, the border band's edge moved by noise
static func weight(sx: float, sz: float) -> float:
	var d := d_at(sx, sz)
	if d > band + jitter + 10.0:
		return 0.0
	if d < -(band + jitter + 10.0):
		return 1.0
	if band <= 0.0:
		return 1.0 if d < 0.0 else 0.0
	var n := Smp.vnoise2(sx / 460.0, sz / 460.0, 8801) * 0.7 + Smp.vnoise2(sx / 140.0, sz / 140.0, 8803) * 0.3
	return 1.0 - smoothstep(-band, band, d + (n - 0.5) * 2.0 * jitter)


## where a point stands along the caldera: 0 at the wall's bench .. 4 at the Spillway, from its nearest point on the stations' line
static func along(sx: float, sz: float) -> float:
	var st := stations()
	if st.size() < 2:
		return 2.0
	var p := Vector2(sx, sz)
	var best := INF
	var t_best := 0.0
	for k in st.size() - 1:
		var a := st[k]
		var ab := st[k + 1] - a
		var u := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 1.0), 0.0, 1.0)
		var dd := p.distance_squared_to(a + ab * u)
		if dd < best:
			best = dd
			t_best = float(k) + u
	return t_best


## the station a point's plants take, dithered so neighbouring stations interleave over ~500 m
static func station_at(sx: float, sz: float, u: float) -> String:
	var t := along(sx, sz) + (u - 0.5) * 0.9
	return STATIONS[clampi(int(round(t)), 0, STATIONS.size() - 1)]


## a hot pool (sphere frame): its warmth reaches the soil round it (xa_godshearth_sites.gd registers each it places)
static func add_vent(sx: float, sz: float, r: float, t_c: float) -> void:
	vents.append({"p": Vector2(sx, sz), "r": r, "t": t_c})


## the floor's fissures (gh_station_look.gd's fiss_n, at its 55 m wavelength): 0..1
static func fissure(sx: float, sz: float) -> float:
	return Smp.vnoise2(sx * 0.018 + 2.4, sz * 0.018 - 1.7, 9239)


## the soil's heat over the air, degrees C, where the caldera's weight is over 0: the fissures' warmth (up to 30 C along the cracks), plus
## each vent's gaussian round its pool (its own temperature at the rim, falling over VENT_SIGMA)
static func heat_at(sx: float, sz: float) -> float:
	var w := weight(sx, sz)
	if w <= 0.0:
		return 0.0
	# (not scaled by the weight: the edge's dither alone sets where the caldera's plants give way, or the heat fading with it
	# doubled the fall across the border, 0.34 in a 60 m bin)
	var t := 4.0 + 30.0 * smoothstep(0.3, 0.8, fissure(sx, sz))
	var p := Vector2(sx, sz)
	for v_v: Variant in vents:
		var v: Dictionary = v_v
		var s := VENT_SIGMA + float(v["r"])
		var d := maxf(p.distance_to(v["p"]) - float(v["r"]), 0.0)
		if d > 3.0 * s:
			continue
		t = maxf(t, float(v["t"]) * exp(-0.5 * (d / s) * (d / s)))
	return t


## the caldera's tree at a point, by the soil's heat and the station (""/no tree, or "?" to leave the point to Xanadu's placer)
static func tree_at(sx: float, sz: float, u_sp: float, u_st: float) -> String:
	var t := heat_at(sx, sz)
	if t >= T_BOIL:
		return ""
	var st := station_at(sx, sz, u_st)
	if t >= T_BELT:
		var p_siphon := 0.52 if st == "ventgrove" else (0.3 if t > 44.0 else 0.18)
		return "cathedral_siphon" if u_sp < p_siphon else "caldera_hearth"
	if t >= T_FRINGE:
		return "bobbysock_ghost" if u_sp < 0.68 else "caldera_hearth"
	return "?"


## the caldera's floor plant at a point by the soil's heat ("" bare, "?" Xanadu's)
static func floor_at(sx: float, sz: float, u_sp: float) -> String:
	var t := heat_at(sx, sz)
	if t >= 48.0:
		return "gh_brimstone_lily" if u_sp < 0.55 else ""
	if t >= T_BELT:
		return "gh_shadecap" if u_sp < 0.42 else ("gh_brimstone_lily" if u_sp < 0.55 else "gh_caldera_cushion")
	return "gh_caldera_cushion" if u_sp < 0.7 else "?"


## the caldera's prototypes into the placer's library (the station's own builder: gh_hearth_flora.gd, its four trees in five
## stages and three floor species). Runs on the placer's worker.
static func build_protos(protos: Dictionary, by_species: Dictionary) -> Dictionary:
	var st := GhHearthFlora.build_prototypes(protos, by_species)
	for sp: String in GhHearthFlora.TREE_SPECIES + GhHearthFlora.UG_SPECIES:
		if by_species.has(sp):
			(by_species[sp] as Dictionary)["gh"] = true
	return st


## the station's own dress (gh_hearth_flora.gd dress_materials, the shared texture cache), once on the main thread; its parts are
## marked so the placer's own dresser passes them by
static func dress(protos: Dictionary, repo: String, tex_cache: Dictionary, dream_k: float) -> int:
	var n := GhHearthFlora.dress_materials(protos, repo, tex_cache, dream_k)
	for pkey: String in protos.keys():
		var nm := pkey.get_slice("|", 1)
		if not (GhHearthFlora.TREE_SPECIES.has(nm) or GhHearthFlora.UG_SPECIES.has(nm)):
			continue
		for pt_v: Variant in (protos[pkey].get("parts", []) as Array):
			(pt_v as Dictionary)["gh_dressed"] = true
	return n


## every species the caldera places (the audit's list)
static func species() -> Array:
	return GhHearthFlora.TREE_SPECIES + GhHearthFlora.UG_SPECIES
